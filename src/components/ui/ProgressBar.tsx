export function ProgressBar({
  value,
  max = 100,
  label,
  showFraction = false,
  accent = "brand",
  size = "md",
}: {
  value: number;
  max?: number;
  label: string;
  showFraction?: boolean;
  accent?: "brand" | "success" | "warning";
  size?: "sm" | "md";
}) {
  const safeMax = max > 0 ? max : 100;
  const clamped = Math.max(0, Math.min(value, safeMax));
  const percent = Math.round((clamped / safeMax) * 100);

  const barColors: Record<typeof accent, string> = {
    brand: "bg-brand",
    success: "bg-success",
    warning: "bg-warning",
  };

  const trackHeight = size === "sm" ? "h-1.5" : "h-2.5";

  return (
    <div className="w-full">
      <div className="mb-1.5 flex items-center justify-between gap-2 text-xs font-medium">
        <span className="text-ink-secondary">{label}</span>
        <span className="font-mono tabular-nums text-ink">
          {showFraction ? `${clamped}/${safeMax} (${percent}%)` : `${percent}%`}
        </span>
      </div>
      <div
        role="progressbar"
        aria-label={label}
        aria-valuemin={0}
        aria-valuemax={safeMax}
        aria-valuenow={clamped}
        className={`${trackHeight} w-full overflow-hidden rounded-full bg-subtle/90 ring-1 ring-inset ring-line`}
      >
        <div
          className={`h-full rounded-full motion-safe:transition-[width] motion-safe:duration-300 motion-safe:ease-out ${barColors[accent]}`}
          style={{ width: `${percent}%` }}
        />
      </div>
    </div>
  );
}
