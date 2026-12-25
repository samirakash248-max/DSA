"use client";

import { useEffect, useRef } from "react";

/**
 * Keeps aria-invalid and aria-describedby synchronized with CSS :user-invalid
 * (plus a WeakMap fallback when :user-invalid isn't supported) and announces
 * validation errors politely after blur/change without premature noise.
 */
export function useAccessibleFormValidation(formRef: React.RefObject<HTMLFormElement | null>) {
  const announcerRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const form = formRef.current;
    if (!form) return;

    const supportsUserInvalid =
      typeof CSS !== "undefined" && CSS.supports("selector(:user-invalid)");
    const dirtyState = new WeakMap<
      Element,
      { hasInteracted: boolean; hasBlurred: boolean }
    >();
    const flagged = new WeakSet<Element>();
    const announced = new WeakSet<Element>();
    let announceTimer: ReturnType<typeof setTimeout> | undefined;
    let announcedField: Element | null = null;

    const linkError = (el: Element, shown: boolean) => {
      const errorId = (el as HTMLElement).dataset?.error;
      if (!errorId) return;
      const ids = (el.getAttribute("aria-describedby") || "")
        .split(/\s+/)
        .filter((id) => id && id !== errorId);
      if (shown) ids.push(errorId);
      if (ids.length) el.setAttribute("aria-describedby", ids.join(" "));
      else el.removeAttribute("aria-describedby");
    };

    const spokenText = (node: HTMLElement): string => {
      const copy = node.cloneNode(true) as HTMLElement;
      copy.querySelectorAll('[aria-hidden="true"]').forEach((n) => n.remove());
      copy.querySelectorAll('[role="img"][aria-label]').forEach((n) => {
        n.replaceWith(`${n.getAttribute("aria-label")}: `);
      });
      return (copy.textContent ?? "").replace(/\s+/g, " ").trim();
    };

    const announceError = (el: HTMLElement) => {
      const errorId = el.dataset?.error;
      if (!errorId) return;
      const errorEl = document.getElementById(errorId);
      const announcer = announcerRef.current;
      if (!errorEl || !announcer) return;

      const labelEl = (el as HTMLInputElement).labels?.[0];
      const label = labelEl ? `${spokenText(labelEl)}: ` : "";
      clearTimeout(announceTimer);
      announcer.textContent = "";
      announcedField = el;
      announceTimer = setTimeout(() => {
        announcer.textContent = label + spokenText(errorEl);
      }, 500);
    };

    const syncAria = (el: Element, announce = false) => {
      if (!el.matches?.("input, select, textarea")) return;
      const htmlEl = el as HTMLInputElement;
      const invalid = supportsUserInvalid
        ? htmlEl.matches(":user-invalid")
        : htmlEl.classList.contains("user-invalid-fallback");

      if (invalid) {
        if (announce && !announced.has(el)) {
          announceError(htmlEl);
          announced.add(el);
        }
        el.setAttribute("aria-invalid", "true");
        linkError(el, true);
        flagged.add(el);
      } else if (flagged.has(el) || el.getAttribute("aria-invalid") !== "true") {
        el.setAttribute("aria-invalid", "false");
        linkError(el, false);
        flagged.delete(el);
        announced.delete(el);
        if (announcedField === el && announcerRef.current) {
          clearTimeout(announceTimer);
          announcerRef.current.textContent = "";
        }
      }
    };

    form.querySelectorAll("input, select, textarea").forEach((el) => syncAria(el));

    const isValidatable = (
      el: EventTarget | null
    ): el is HTMLInputElement | HTMLSelectElement | HTMLTextAreaElement =>
      el instanceof HTMLInputElement ||
      el instanceof HTMLSelectElement ||
      el instanceof HTMLTextAreaElement;

    const onBlur = (e: Event) => {
      const target = e.target;
      if (!supportsUserInvalid && isValidatable(target)) {
        const st = dirtyState.get(target) ?? { hasInteracted: false, hasBlurred: false };
        st.hasBlurred = true;
        dirtyState.set(target, st);
        if (st.hasInteracted) {
          const valid = target.validity.valid;
          target.classList.toggle("user-invalid-fallback", !valid);
          target.classList.toggle("user-valid-fallback", valid);
        }
      }
      if (e.target instanceof Element) syncAria(e.target, true);
    };

    const onInput = (e: Event) => {
      const target = e.target;
      if (!supportsUserInvalid && isValidatable(target)) {
        const st = dirtyState.get(target) ?? { hasInteracted: false, hasBlurred: false };
        st.hasInteracted = true;
        dirtyState.set(target, st);
        if (st.hasBlurred) {
          const valid = target.validity.valid;
          target.classList.toggle("user-invalid-fallback", !valid);
          target.classList.toggle("user-valid-fallback", valid);
        }
      }
      if (e.target instanceof Element && e.target.hasAttribute("aria-invalid")) {
        syncAria(e.target, false);
      }
    };

    const onChange = (e: Event) => {
      if (e.target instanceof Element) syncAria(e.target, true);
    };

    const onInvalid = (e: Event) => {
      const target = e.target;
      if (!supportsUserInvalid && isValidatable(target)) {
        dirtyState.set(target, { hasInteracted: true, hasBlurred: true });
        target.classList.add("user-invalid-fallback");
        target.classList.remove("user-valid-fallback");
      }
      if (e.target instanceof Element) {
        announced.add(e.target);
        syncAria(e.target, false);
      }
    };

    const onReset = () => {
      setTimeout(() => {
        Array.from(form.elements).forEach((el) => {
          dirtyState.delete(el);
          el.classList.remove("user-invalid-fallback", "user-valid-fallback");
          syncAria(el, false);
        });
      });
    };

    form.addEventListener("blur", onBlur, true);
    form.addEventListener("input", onInput);
    form.addEventListener("change", onChange, true);
    form.addEventListener("invalid", onInvalid, true);
    form.addEventListener("reset", onReset, true);

    return () => {
      clearTimeout(announceTimer);
      form.removeEventListener("blur", onBlur, true);
      form.removeEventListener("input", onInput);
      form.removeEventListener("change", onChange, true);
      form.removeEventListener("invalid", onInvalid, true);
      form.removeEventListener("reset", onReset, true);
    };
  }, [formRef]);

  return announcerRef;
}

export function FormLiveAnnouncer({
  announcerRef,
}: {
  announcerRef: React.RefObject<HTMLDivElement | null>;
}) {
  return (
    <div
      ref={announcerRef}
      aria-live="polite"
      className="visually-hidden"
    />
  );
}
