import type { ReactNode } from "react";

interface ConceptDiagramProps {
  type: string;
  title: string;
}

function DiagramFrame({
  caption,
  ariaLabel,
  children,
}: {
  caption: string;
  ariaLabel: string;
  children: ReactNode;
}) {
  return (
    <figure className="rounded-xl border border-line bg-elevated p-4">
      <svg
        role="img"
        aria-label={ariaLabel}
        viewBox="0 0 560 170"
        className="h-auto w-full max-w-xl mx-auto overflow-visible"
      >
        <defs>
          <marker
            id="dsa-arrow"
            viewBox="0 0 10 10"
            refX="8"
            refY="5"
            markerWidth="6"
            markerHeight="6"
            orient="auto-start-reverse"
          >
            <path d="M 0 1 L 10 5 L 0 9 z" fill="var(--brand-primary)" />
          </marker>
          <marker
            id="dsa-arrow-muted"
            viewBox="0 0 10 10"
            refX="8"
            refY="5"
            markerWidth="6"
            markerHeight="6"
            orient="auto-start-reverse"
          >
            <path d="M 0 1 L 10 5 L 0 9 z" fill="var(--ink-muted)" />
          </marker>
        </defs>
        {children}
      </svg>
      <figcaption className="mt-2 text-center text-xs font-medium text-ink-muted">
        {caption}
      </figcaption>
    </figure>
  );
}

function Box({
  x,
  y,
  w = 54,
  h = 40,
  label,
  sub,
  highlight = false,
}: {
  x: number;
  y: number;
  w?: number;
  h?: number;
  label: string;
  sub?: string;
  highlight?: boolean;
}) {
  return (
    <g>
      <rect
        x={x}
        y={y}
        width={w}
        height={h}
        rx={8}
        fill={highlight ? "var(--brand-soft)" : "var(--bg-surface)"}
        stroke={highlight ? "var(--brand-primary)" : "var(--border-strong)"}
        strokeWidth={highlight ? 2 : 1.5}
      />
      <text
        x={x + w / 2}
        y={y + h / 2 + 5}
        textAnchor="middle"
        fill="var(--ink-primary)"
        fontSize="14"
        fontWeight="700"
        fontFamily="var(--font-mono)"
      >
        {label}
      </text>
      {sub ? (
        <text
          x={x + w / 2}
          y={y + h + 15}
          textAnchor="middle"
          fill="var(--ink-muted)"
          fontSize="11"
          fontFamily="var(--font-mono)"
        >
          {sub}
        </text>
      ) : null}
    </g>
  );
}

function NodeCircle({
  cx,
  cy,
  label,
  r = 20,
  highlight = false,
}: {
  cx: number;
  cy: number;
  label: string;
  r?: number;
  highlight?: boolean;
}) {
  return (
    <g>
      <circle
        cx={cx}
        cy={cy}
        r={r}
        fill={highlight ? "var(--brand-soft)" : "var(--bg-surface)"}
        stroke={highlight ? "var(--brand-primary)" : "var(--border-strong)"}
        strokeWidth={highlight ? 2 : 1.5}
      />
      <text
        x={cx}
        y={cy + 5}
        textAnchor="middle"
        fill="var(--ink-primary)"
        fontSize="13"
        fontWeight="700"
        fontFamily="var(--font-mono)"
      >
        {label}
      </text>
    </g>
  );
}

export function ConceptDiagram({ type, title }: ConceptDiagramProps) {
  switch (type) {
    case "two_pointers":
      return (
        <DiagramFrame
          ariaLabel="Two Pointers diagram showing left pointer at index 0 and right pointer at index 4 moving inward"
          caption="Converging pointers narrow the search space from both ends in O(1) space."
        >
          {[1, 2, 4, 7, 11].map((val, idx) => (
            <Box
              key={val}
              x={110 + idx * 70}
              y={55}
              label={String(val)}
              sub={`i=${idx}`}
              highlight={idx === 1 || idx === 3}
            />
          ))}
          <text x="137" y="34" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
            L →
          </text>
          <line x1="137" y1="38" x2="137" y2="52" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <text x="417" y="34" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
            ← R
          </text>
          <line x1="417" y1="38" x2="417" y2="52" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <text x="280" y="142" textAnchor="middle" fill="var(--ink-secondary)" fontSize="12">
            sum &lt; target: L++   |   sum &gt; target: R--
          </text>
        </DiagramFrame>
      );

    case "sliding_window":
      return (
        <DiagramFrame
          ariaLabel="Sliding window bracket covering elements b, c, a with left and right bounds sliding forward"
          caption="Expand R to include new elements; shrink L only when the window rule breaks."
        >
          <rect
            x="168"
            y="45"
            width="218"
            height="62"
            rx={12}
            fill="var(--brand-soft)"
            stroke="var(--brand-primary)"
            strokeWidth="2"
            strokeDasharray="5 3"
          />
          {["a", "b", "c", "a", "b"].map((ch, idx) => (
            <Box
              key={`${ch}-${idx}`}
              x={110 + idx * 70}
              y={55}
              label={ch}
              sub={idx === 1 ? "L" : idx === 3 ? "R" : undefined}
              highlight={idx >= 1 && idx <= 3}
            />
          ))}
          <text x="280" y="28" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
            Active Window [L..R] (length = R - L + 1)
          </text>
          <text x="280" y="148" textAnchor="middle" fill="var(--ink-secondary)" fontSize="12">
            Each element enters once (R++) and exits at most once (L++) → O(n)
          </text>
        </DiagramFrame>
      );

    case "linked_list":
      return (
        <DiagramFrame
          ariaLabel="Linked list reversal and fast/slow pointers diagram showing nodes 1, 2, 3 and pointer rewiring"
          caption="Save next before redirecting curr.next = prev; advance slow by 1x and fast by 2x."
        >
          <Box x={45} y={55} w={64} label="null" sub="prev" />
          <Box x={155} y={55} w={64} label="1" sub="curr" highlight />
          <Box x={285} y={55} w={64} label="2" sub="nxt" />
          <Box x={415} y={55} w={64} label="3" sub="tail" />
          <line x1="155" y1="75" x2="115" y2="75" stroke="var(--brand-primary)" strokeWidth="2.5" markerEnd="url(#dsa-arrow)" />
          <line x1="255" y1="75" x2="281" y2="75" stroke="var(--ink-muted)" strokeWidth="2" markerEnd="url(#dsa-arrow-muted)" />
          <line x1="349" y1="75" x2="411" y2="75" stroke="var(--ink-muted)" strokeWidth="2" markerEnd="url(#dsa-arrow-muted)" />
          <text x="280" y="28" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
            1. Save nxt = curr.next   2. Flip curr.next = prev
          </text>
          <text x="280" y="148" textAnchor="middle" fill="var(--ink-secondary)" fontSize="12">
            Tortoise (slow: +1) &amp; Hare (fast: +2) detect cycles and midpoints in O(1) space
          </text>
        </DiagramFrame>
      );

    case "recursion_stack":
    case "backtracking_tree":
      return (
        <DiagramFrame
          ariaLabel="Call stack and recursive decision tree diagram showing frames pushing down and unwinding back up"
          caption={
            type === "backtracking_tree"
              ? "Choose -> Explore -> Unchoose walks down branches and pops back cleanly."
              : "Frames stack downward until hitting the base case, then unwind return values upward."
          }
        >
          <NodeCircle cx={280} cy={32} label={type === "backtracking_tree" ? "[]" : "f(3)"} highlight />
          <NodeCircle cx={180} cy={92} label={type === "backtracking_tree" ? "[1]" : "f(2)"} />
          <NodeCircle cx={380} cy={92} label={type === "backtracking_tree" ? "[2]" : "f(1)"} />
          <NodeCircle cx={125} cy={145} label={type === "backtracking_tree" ? "[1,2]" : "1"} highlight />
          <NodeCircle cx={235} cy={145} label={type === "backtracking_tree" ? "[1]" : "0"} />
          <line x1="264" y1="45" x2="195" y2="76" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <line x1="296" y1="45" x2="365" y2="76" stroke="var(--ink-muted)" strokeWidth="1.5" markerEnd="url(#dsa-arrow-muted)" />
          <line x1="166" y1="108" x2="138" y2="128" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <line x1="194" y1="108" x2="222" y2="128" stroke="var(--ink-muted)" strokeWidth="1.5" markerEnd="url(#dsa-arrow-muted)" />
        </DiagramFrame>
      );

    case "binary_tree":
    case "bst":
    case "heap":
    case "segment_tree":
    case "trie":
      return (
        <DiagramFrame
          ariaLabel={`${title} hierarchical tree diagram showing root, left, and right relationships`}
          caption={
            type === "bst"
              ? "Every left descendant < node < every right descendant."
              : type === "heap"
                ? "Min Heap keeps smallest priority at root index 0."
                : type === "trie"
                  ? "Shared prefixes walk along common root-to-child letter paths."
                  : type === "segment_tree"
                    ? "Parent nodes store sums/aggregates over merged child sub-ranges."
                    : "Each node combines left and right subtree answers bottom-up."
          }
        >
          <NodeCircle
            cx={280}
            cy={34}
            label={type === "trie" ? "root" : type === "heap" ? "2" : type === "segment_tree" ? "[0..3]" : "5"}
            highlight
          />
          <NodeCircle
            cx={175}
            cy={92}
            label={type === "trie" ? "a" : type === "heap" ? "4" : type === "segment_tree" ? "[0..1]" : "3"}
          />
          <NodeCircle
            cx={385}
            cy={92}
            label={type === "trie" ? "b" : type === "heap" ? "5" : type === "segment_tree" ? "[2..3]" : "8"}
          />
          <NodeCircle
            cx={120}
            cy={146}
            label={type === "trie" ? "p*" : type === "heap" ? "8" : type === "segment_tree" ? "0" : "1"}
          />
          <NodeCircle
            cx={230}
            cy={146}
            label={type === "trie" ? "t" : type === "heap" ? "9" : type === "segment_tree" ? "1" : "4"}
          />
          <line x1="262" y1="45" x2="192" y2="77" stroke="var(--brand-primary)" strokeWidth="2" />
          <line x1="298" y1="45" x2="368" y2="77" stroke="var(--ink-muted)" strokeWidth="1.5" />
          <line x1="162" y1="108" x2="132" y2="130" stroke="var(--brand-primary)" strokeWidth="2" />
          <line x1="188" y1="108" x2="218" y2="130" stroke="var(--ink-muted)" strokeWidth="1.5" />
        </DiagramFrame>
      );

    case "graph_bfs_dfs":
    case "topo_sort":
    case "dsu":
    case "mst_bellman":
      return (
        <DiagramFrame
          ariaLabel={`${title} graph diagram showing connected nodes and directed or weighted edges`}
          caption={
            type === "topo_sort"
              ? "Process in-degree 0 nodes first, unlocking downstream prerequisites."
              : type === "dsu"
                ? "find(x) compresses paths straight to the component root."
                : "Track visited nodes on enqueue to explore connected components safely."
          }
        >
          <NodeCircle cx={115} cy={85} label="0" highlight />
          <NodeCircle cx={245} cy={40} label="1" />
          <NodeCircle cx={245} cy={130} label="2" />
          <NodeCircle cx={395} cy={85} label="3" highlight />
          <line x1="133" y1="76" x2="225" y2="46" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <line x1="133" y1="94" x2="225" y2="124" stroke="var(--ink-muted)" strokeWidth="1.8" markerEnd="url(#dsa-arrow-muted)" />
          <line x1="265" y1="46" x2="375" y2="76" stroke="var(--brand-primary)" strokeWidth="2" markerEnd="url(#dsa-arrow)" />
          <line x1="265" y1="124" x2="375" y2="94" stroke="var(--ink-muted)" strokeWidth="1.8" markerEnd="url(#dsa-arrow-muted)" />
        </DiagramFrame>
      );

    case "stack_lifo":
    case "queue_deque":
      return (
        <DiagramFrame
          ariaLabel={
            type === "stack_lifo"
              ? "LIFO Stack diagram showing push and pop at the top"
              : "Deque diagram showing pollFirst at front and offerLast or pollLast at back"
          }
          caption={
            type === "stack_lifo"
              ? "LIFO: Push & pop from the top only in O(1)."
              : "Deque: O(1) operations at both the front and back ends."
          }
        >
          {[10, 20, 30, 40].map((v, i) => (
            <Box
              key={v}
              x={135 + i * 68}
              y={65}
              label={String(v)}
              highlight={i === 3 || (type === "queue_deque" && i === 0)}
            />
          ))}
          {type === "stack_lifo" ? (
            <text x="368" y="45" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
              Top (Push / Pop)
            </text>
          ) : (
            <>
              <text x="160" y="45" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
                ← Front (pollFirst)
              </text>
              <text x="368" y="45" textAnchor="middle" fill="var(--brand-primary)" fontSize="12" fontWeight="700">
                Back (offerLast / pollLast) →
              </text>
            </>
          )}
        </DiagramFrame>
      );

    default:
      return (
        <DiagramFrame
          ariaLabel={`${title} step-by-step data flow diagram`}
          caption="Transform input state cleanly step by step toward the target invariant."
        >
          <Box x={70} y={62} w={110} label="Input" highlight />
          <Box x={225} y={62} w={110} label="Pattern" highlight />
          <Box x={380} y={62} w={110} label="Result" highlight />
          <line x1="182" y1="82" x2="221" y2="82" stroke="var(--brand-primary)" strokeWidth="2.5" markerEnd="url(#dsa-arrow)" />
          <line x1="337" y1="82" x2="376" y2="82" stroke="var(--brand-primary)" strokeWidth="2.5" markerEnd="url(#dsa-arrow)" />
        </DiagramFrame>
      );
  }
}
