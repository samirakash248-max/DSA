export function PageSkeleton() {
  return (
    <div
      aria-busy="true"
      aria-label="Loading content"
      className="space-y-6 animate-pulse"
    >
      <div className="space-y-2">
        <div className="h-8 w-56 rounded-lg bg-subtle" />
        <div className="h-4 w-96 max-w-full rounded bg-subtle" />
      </div>
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {[1, 2, 3, 4].map((i) => (
          <div
            key={i}
            className="h-28 rounded-xl border border-line bg-surface p-5"
          >
            <div className="h-4 w-24 rounded bg-subtle" />
            <div className="mt-4 h-7 w-16 rounded bg-subtle" />
          </div>
        ))}
      </div>
      <div className="h-64 rounded-xl border border-line bg-surface p-6">
        <div className="h-5 w-44 rounded bg-subtle" />
        <div className="mt-4 space-y-3">
          <div className="h-4 w-full rounded bg-subtle" />
          <div className="h-4 w-5/6 rounded bg-subtle" />
          <div className="h-4 w-2/3 rounded bg-subtle" />
        </div>
      </div>
    </div>
  );
}
