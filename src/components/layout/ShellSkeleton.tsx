import { PageSkeleton } from "@/components/ui/PageSkeleton";

export function ShellSkeleton() {
  return (
    <div className="flex min-h-screen flex-1 bg-canvas">
      <aside className="hidden lg:flex lg:w-68 lg:shrink-0 lg:flex-col lg:border-e lg:border-line lg:bg-surface p-4">
        <div className="h-9 w-36 rounded-lg bg-subtle animate-pulse" />
        <div className="mt-8 space-y-2.5">
          {[1, 2, 3, 4, 5, 6].map((i) => (
            <div key={i} className="h-10 rounded-lg bg-subtle animate-pulse" />
          ))}
        </div>
      </aside>
      <div className="flex flex-1 flex-col">
        <div className="h-16 border-b border-line bg-surface" />
        <main id="main-content" tabIndex={-1} className="mx-auto w-full max-w-6xl flex-1 px-4 py-6 sm:px-6 lg:px-8">
          <PageSkeleton />
        </main>
      </div>
    </div>
  );
}
