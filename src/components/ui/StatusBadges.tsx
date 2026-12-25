import {
  Bookmark,
  BookOpen,
  CheckCircle2,
  Circle,
  Clock,
  RotateCcw,
} from "lucide-react";
import type {
  ConceptStatus,
  DifficultyBand,
  QuestionDifficulty,
  QuestionStatus,
  TopicStatus,
} from "@/types/database";

export function DifficultyBadge({
  difficulty,
}: {
  difficulty: QuestionDifficulty;
}) {
  const styles: Record<
    QuestionDifficulty,
    { label: string; classes: string; dotClass: string }
  > = {
    easy: {
      label: "Easy",
      classes: "bg-success-soft text-success border-success/25",
      dotClass: "bg-success",
    },
    medium: {
      label: "Medium",
      classes: "bg-warning-soft text-warning border-warning/25",
      dotClass: "bg-warning",
    },
    hard: {
      label: "Hard",
      classes: "bg-danger-soft text-danger border-danger/25",
      dotClass: "bg-danger",
    },
  };

  const cfg = styles[difficulty];

  return (
    <span
      className={`inline-flex min-h-6 shrink-0 items-center gap-1.5 whitespace-nowrap rounded-full border px-2.5 py-0.5 text-xs font-semibold tracking-tight ${cfg.classes}`}
    >
      <span
        aria-hidden="true"
        className={`h-1.5 w-1.5 shrink-0 rounded-full ${cfg.dotClass}`}
      />
      <span>{cfg.label}</span>
    </span>
  );
}

export function QuestionStatusBadge({ status }: { status: QuestionStatus }) {
  const map: Record<
    QuestionStatus,
    { label: string; classes: string; icon: typeof Circle }
  > = {
    todo: {
      label: "To Do",
      classes: "bg-elevated text-ink-secondary border-line",
      icon: Circle,
    },
    attempted: {
      label: "Attempted",
      classes: "bg-warning-soft text-warning border-warning/30",
      icon: Clock,
    },
    solved: {
      label: "Solved",
      classes: "bg-success-soft text-success border-success/30",
      icon: CheckCircle2,
    },
    review: {
      label: "Review",
      classes: "bg-brand-soft text-brand border-brand/30",
      icon: RotateCcw,
    },
  };

  const cfg = map[status];
  const Icon = cfg.icon;

  return (
    <span
      className={`inline-flex min-h-6 shrink-0 items-center gap-1 whitespace-nowrap rounded-full border px-2.5 py-0.5 text-xs font-semibold ${cfg.classes}`}
    >
      <Icon className="h-3 w-3 shrink-0" aria-hidden="true" />
      <span>{cfg.label}</span>
    </span>
  );
}

export function ConceptStatusBadge({ status }: { status: ConceptStatus }) {
  const map: Record<
    ConceptStatus,
    { label: string; classes: string; icon: typeof Circle }
  > = {
    not_started: {
      label: "Not Started",
      classes: "bg-elevated text-ink-secondary border-line",
      icon: Circle,
    },
    in_progress: {
      label: "In Progress",
      classes: "bg-warning-soft text-warning border-warning/30",
      icon: BookOpen,
    },
    completed: {
      label: "Understood",
      classes: "bg-success-soft text-success border-success/30",
      icon: CheckCircle2,
    },
  };

  const cfg = map[status];
  const Icon = cfg.icon;

  return (
    <span
      className={`inline-flex min-h-6 shrink-0 items-center gap-1 whitespace-nowrap rounded-full border px-2.5 py-0.5 text-xs font-semibold ${cfg.classes}`}
    >
      <Icon className="h-3 w-3 shrink-0" aria-hidden="true" />
      <span>{cfg.label}</span>
    </span>
  );
}

export function StageBandBadge({ band }: { band: DifficultyBand }) {
  const labels: Record<DifficultyBand, { label: string; classes: string }> = {
    beginner: {
      label: "Beginner Friendly",
      classes: "bg-success-soft text-success border-success/30",
    },
    intermediate: {
      label: "Core Patterns",
      classes: "bg-brand-soft text-brand border-brand/30",
    },
    advanced: {
      label: "Advanced Synthesis",
      classes: "bg-warning-soft text-warning border-warning/30",
    },
  };

  const cfg = labels[band];

  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-xs font-semibold ${cfg.classes}`}
    >
      <span>{cfg.label}</span>
    </span>
  );
}

export function BookmarkBadge({ active }: { active: boolean }) {
  if (!active) return null;
  return (
    <span className="inline-flex items-center gap-1 rounded-full border border-brand/30 bg-brand-soft px-2 py-0.5 text-xs font-medium text-brand">
      <Bookmark className="h-3 w-3 fill-current" aria-hidden="true" />
      <span>Saved</span>
    </span>
  );
}

export function TopicStatusBadge({ status }: { status: TopicStatus }) {
  const map: Record<
    TopicStatus,
    { label: string; classes: string; icon: typeof Circle }
  > = {
    not_started: {
      label: "Not Started",
      classes: "bg-elevated text-ink-secondary border-line",
      icon: Circle,
    },
    in_progress: {
      label: "In Progress",
      classes: "bg-warning-soft text-warning border-warning/30",
      icon: Clock,
    },
    completed: {
      label: "Completed",
      classes: "bg-success-soft text-success border-success/30",
      icon: CheckCircle2,
    },
  };

  const cfg = map[status];
  const Icon = cfg.icon;

  return (
    <span
      className={`inline-flex min-h-6 shrink-0 items-center gap-1 whitespace-nowrap rounded-full border px-2.5 py-0.5 text-xs font-semibold ${cfg.classes}`}
    >
      <Icon className="h-3 w-3 shrink-0" aria-hidden="true" />
      <span>{cfg.label}</span>
    </span>
  );
}
