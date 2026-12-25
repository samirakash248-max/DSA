import type { SeedConcept } from "./concepts-part1";

export const CONCEPTS_PART_2: SeedConcept[] = [
  {
    stageSlug: "trees",
    slug: "binary-trees-dfs-bfs",
    title: "Binary Trees: Traversals, Depth & Diameter",
    category: "Trees & Heaps",
    summary: "Navigate trees recursively with DFS (Pre/In/Post-order) or level-by-level with Queue BFS.",
    intuition: "DFS dives down one lineage to the leaves before backtracking; BFS sweeps horizontally across each generation level by level.",
    overview:
      "Each binary tree `TreeNode` has at most two children (`left` and `right`). Post-order DFS computes child heights bottom-up so parent nodes derive both max depth (`1 + Math.max(left, right)`) and diameter (`Math.max(best, left + right)`) in one O(n) pass. BFS uses an `ArrayDeque` and snapshots `q.size()` per level.",
    whyUseful:
      "Hierarchical data—DOM trees, file systems, ASTs, and decision structures—depend on clean DFS/BFS traversals.",
    workedExample: {
      title: "Computing depth and diameter on [1 -> (2, 3), 2 -> (4, 5)]",
      input: "root = 1, left = 2 (children 4, 5), right = 3",
      trace: [
        "Leaves 4, 5, 3 each have depth 1.",
        "Node 2: left=1, right=1 -> candidate diameter=2, returns depth=2.",
        "Node 1: left=2, right=1 -> candidate diameter=2+1=3, returns depth=3.",
      ],
      output: "Max Depth = 3, Diameter = 3 edges",
    },
    whenToUse: [
      "Problem involves TreeNode with left/right references asking for depth, diameter, symmetry, or paths.",
      "Asked for level-by-level grouping or minimum depth -> use ArrayDeque BFS.",
    ],
    diagramType: "binary_tree",
    walkthroughSteps: [
      {
        title: "Choose DFS vs BFS",
        detail: "Use recursive DFS for subtree height/diameter; use `ArrayDeque` BFS for level order.",
      },
      {
        title: "Return height while updating diameter field",
        detail: "At each node compute left = depth(node.left), right = depth(node.right), update best = Math.max(best, left + right), and return 1 + Math.max(left, right).",
      },
    ],
    keyTakeaways: [
      "DFS uses O(h) recursion space; BFS uses O(width) queue space.",
      "Bottom-up DFS calculates diameter in O(n) instead of O(n²).",
    ],
    commonPitfalls: [
      "Recomputing height inside every node for Diameter, making runtime O(n²).",
      "Forgetting `int size = q.size();` snapshot before looping over a BFS level.",
    ],
    codeSnippets: {
      java: `class TreeNode {
    int val;
    TreeNode left, right;
    TreeNode(int val) { this.val = val; }
}

class Solution {
    private int best = 0;

    public int diameterOfBinaryTree(TreeNode root) {
        best = 0;
        depth(root);
        return best;
    }

    private int depth(TreeNode node) {
        if (node == null) {
            return 0;
        }
        int left = depth(node.left);
        int right = depth(node.right);
        best = Math.max(best, left + right);
        return 1 + Math.max(left, right);
    }
}`,
    },
    timeComplexity: "O(n)",
    spaceComplexity: "O(h) DFS / O(n) BFS",
    orderIndex: 18,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "trees",
    slug: "binary-search-trees",
    title: "Binary Search Trees (BST)",
    category: "Trees & Heaps",
    summary: "Use strict long ancestor bounds (low, high) and sorted In-Order traversals on BSTs.",
    intuition: "A BST freezes Binary Search into tree pointers—every left descendant is strictly smaller and every right descendant is strictly larger.",
    overview:
      "In a valid BST, every value in the entire left subtree must be `< node.val`, and every value in the entire right subtree must be `> node.val`. Passing `(long low, long high)` bounds down validates this invariant safely even at `Integer.MIN_VALUE` and `Integer.MAX_VALUE`.",
    whyUseful:
      "Enables O(h) search, LCA lookup without parent pointers, and O(h + k) Kth-smallest queries without sorting.",
    workedExample: {
      title: "Validating root=5, left=1, right=4",
      input: "5 -> (left: 1, right: 4)",
      trace: [
        "Root 5 checked in (-inf, +inf) -> valid.",
        "Left child 1 checked in (-inf, 5) -> valid.",
        "Right child 4 checked in (5, +inf) -> 4 <= 5 -> invalid!",
      ],
      output: "false",
    },
    whenToUse: [
      "Problem specifies a Binary Search Tree (BST) rather than a general binary tree.",
      "Asked for Kth smallest element, BST validation, or Lowest Common Ancestor in a BST.",
    ],
    diagramType: "bst",
    walkthroughSteps: [
      {
        title: "Pass inherited (long low, long high) bounds top-down",
        detail: "Left child narrows `high = node.val`; right child narrows `low = node.val`.",
      },
      {
        title: "Walk In-Order (Left -> Node -> Right) for sorted order",
        detail: "Stop as soon as k nodes have been visited for Kth Smallest.",
      },
    ],
    keyTakeaways: [
      "In-Order traversal of any BST produces sorted ascending values.",
      "Use `long` sentinel bounds in Java so nodes equal to `Integer.MIN_VALUE` or `Integer.MAX_VALUE` pass.",
    ],
    commonPitfalls: [
      "Only checking immediate children (`left.val < root.val < right.val`) misses invalid deep grandchildren.",
      "Using `Integer.MIN_VALUE` / `Integer.MAX_VALUE` as exclusive bounds instead of `Long.MIN_VALUE` / `Long.MAX_VALUE`.",
    ],
    codeSnippets: {
      java: `class TreeNode {
    int val;
    TreeNode left, right;
    TreeNode(int val) { this.val = val; }
}

class Solution {
    public boolean isValidBST(TreeNode root) {
        return validate(root, Long.MIN_VALUE, Long.MAX_VALUE);
    }

    private boolean validate(TreeNode node, long low, long high) {
        if (node == null) {
            return true;
        }
        if (node.val <= low || node.val >= high) {
            return false;
        }
        return validate(node.left, low, node.val)
            && validate(node.right, node.val, high);
    }
}`,
    },
    timeComplexity: "O(h) search / O(n) validate",
    spaceComplexity: "O(h)",
    orderIndex: 19,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "heaps",
    slug: "heaps-and-priority-queues",
    title: "Heaps, Priority Queues & Top-K Problems",
    category: "Trees & Heaps",
    summary: "Peek the smallest or largest item in O(1) and push/pop priorities in O(log k) with Java PriorityQueue.",
    intuition: "To track the top 3 marathon times without storing everyone, keep a 3-slot Min Heap and evict the slowest of the 3 whenever a faster runner crosses.",
    overview:
      "A Binary Heap is a complete tree stored in an array where parents are smaller than children (Min Heap). Java's `PriorityQueue<Integer>` is a Min Heap by default—maintaining size K gives the Kth Largest element at `minHeap.peek()` in O(n log k) time.",
    whyUseful:
      "Powers Top-K streaming queries, K-way list merges, task scheduling, and Dijkstra's shortest path.",
    workedExample: {
      title: "Finding 3rd largest in stream [4, 5, 8, 2]",
      input: "nums = [4, 5, 8, 2], k = 3",
      trace: [
        "offer 4, 5, 8 -> heap=[4, 5, 8] (size 3, peek=4)",
        "offer 2 -> heap=[2, 4, 5, 8] (size 4 > 3) -> poll 2 -> heap=[4, 5, 8]",
        "Return minHeap.peek() = 4 (3rd largest!)",
      ],
      output: "4",
    },
    whenToUse: [
      "Problem asks for Kth largest/smallest, Top-K frequent, median of stream, or merging K sorted lists.",
      "You repeatedly need the current minimum/maximum while inserting dynamically.",
    ],
    diagramType: "heap",
    walkthroughSteps: [
      {
        title: "Keep heap size capped at k",
        detail: "Call `minHeap.offer(num)`; if `minHeap.size() > k`, call `minHeap.poll()` to discard the smallest.",
      },
      {
        title: "Use Collections.reverseOrder() for a Max Heap in Java",
        detail: "Write `new PriorityQueue<>(Collections.reverseOrder())` or `(a, b) -> Integer.compare(b, a)` instead of negating ints.",
      },
    ],
    keyTakeaways: [
      "Top-K Largest uses a size-K Min Heap; Top-K Smallest uses a size-K Max Heap.",
      "Peek O(1), `offer`/`poll` O(log k).",
    ],
    commonPitfalls: [
      "Using a Max Heap of size n when a size-k Min Heap saves both time and memory.",
      "Writing comparator `(a, b) -> b - a`, which overflows on extreme integers (always use `Integer.compare(b, a)`).",
    ],
    codeSnippets: {
      java: `import java.util.PriorityQueue;

class Solution {
    public int findKthLargest(int[] nums, int k) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();
        for (int num : nums) {
            minHeap.offer(num);
            if (minHeap.size() > k) {
                minHeap.poll();
            }
        }
        return minHeap.peek();
    }
}`,
    },
    timeComplexity: "O(n log k)",
    spaceComplexity: "O(k)",
    orderIndex: 20,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "graphs",
    slug: "graphs-bfs-dfs",
    title: "Graphs: BFS, DFS & Grid Components",
    category: "Graphs & DSU",
    summary: "Traverse networks and 2D grids safely without infinite loops using a visited boolean array or HashSet.",
    intuition: "Unlike trees, graphs can loop in circles—always mark a room visited the moment you step toward it so you never walk in circles.",
    overview:
      "Graphs store vertices and edges as adjacency lists (`List<List<Integer>>` or `Map<Integer, List<Integer>>`) or implicit 2D `char[][]` grids. DFS explores connected components recursively; BFS spreads outward in waves via `ArrayDeque` to find shortest unweighted distances.",
    whyUseful:
      "Models maps, social networks, grids, and state transitions where edges connect arbitrarily.",
    workedExample: {
      title: "Counting islands on a 2x3 grid",
      input: "grid = [['1','1','0'], ['0','0','1']]",
      trace: [
        "(0,0) is '1' -> islands=1 -> DFS sinks (0,0) and (0,1) to '0'",
        "(1,2) is '1' -> islands=2 -> DFS sinks (1,2) to '0'",
      ],
      output: "2 islands",
    },
    whenToUse: [
      "2D grid flood fill, connected islands, cloning graphs, or shortest steps without edge weights.",
      "Simultaneous spreading from multiple sources (Multi-Source BFS).",
    ],
    diagramType: "graph_bfs_dfs",
    walkthroughSteps: [
      {
        title: "Mark visited on enqueue in BFS",
        detail: "Record a node as visited immediately when calling `q.offer(...)`—not when polling.",
      },
      {
        title: "Iterate 4 grid directions cleanly",
        detail: "Loop over `static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};` and check bounds first.",
      },
    ],
    keyTakeaways: [
      "Graph BFS and DFS run in O(V + E) time.",
      "Multi-source BFS enqueues all initial sources at step 0.",
    ],
    commonPitfalls: [
      "Marking nodes visited on poll instead of offer in BFS, causing duplicate queue entries and TLE.",
      "Comparing grid characters with double quotes `\"1\"` instead of single-quoted char `'1'`.",
    ],
    codeSnippets: {
      java: `class Solution {
    private static final int[][] DIRS = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}};

    public int numIslands(char[][] grid) {
        int rows = grid.length;
        int cols = grid[0].length;
        int islands = 0;

        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if (grid[r][c] == '1') {
                    islands++;
                    dfs(grid, r, c);
                }
            }
        }
        return islands;
    }

    private void dfs(char[][] grid, int r, int c) {
        if (r < 0 || c < 0 || r >= grid.length || c >= grid[0].length || grid[r][c] != '1') {
            return;
        }
        grid[r][c] = '0';
        for (int[] d : DIRS) {
            dfs(grid, r + d[0], c + d[1]);
        }
    }
}`,
    },
    timeComplexity: "O(V + E)",
    spaceComplexity: "O(V)",
    orderIndex: 21,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "graphs",
    slug: "topological-sort-and-union-find",
    title: "Cycle Detection, Topological Sort & Shortest Paths",
    category: "Graphs & DSU",
    summary: "Order prerequisites with Kahn's algorithm, detect directed cycles, and run Dijkstra for weighted paths.",
    intuition: "Take courses with zero unmet prerequisites first; each finished course reduces waiting neighbors' prerequisite counts until all unlock—or a cycle gets stuck.",
    overview:
      "Kahn's Topological Sort tracks incoming edge counts (`indegree[]`) in a directed graph: processing fewer than V nodes proves a cycle exists. For weighted graphs with non-negative weights, Dijkstra uses a `PriorityQueue<int[]>` Min Heap to settle shortest paths greedily.",
    whyUseful:
      "Solves dependency scheduling, build orders, deadlock detection, and network routing delays.",
    workedExample: {
      title: "Course Schedule: 2 courses, [1, 0] (0 before 1)",
      input: "numCourses = 2, prerequisites = [[1, 0]]",
      trace: [
        "adj[0] = [1], indegree = [0, 1]",
        "Queue starts with [0] (indegree 0)",
        "Poll 0 (taken=1) -> decrement indegree[1] to 0 -> offer 1",
        "Poll 1 (taken=2) -> taken == 2 -> true!",
      ],
      output: "true",
    },
    whenToUse: [
      "Directed dependencies, prerequisites, or 'can finish all tasks' -> Kahn's Topological Sort.",
      "Weighted graph asking for minimum time/cost with positive edge weights -> Dijkstra.",
    ],
    diagramType: "topo_sort",
    walkthroughSteps: [
      {
        title: "Build adjacency list and indegree array",
        detail: "For `[course, prereq]`, add directed edge `prereq -> course` and increment `indegree[course]++`.",
      },
      {
        title: "Poll 0-indegree nodes via BFS",
        detail: "Decrement neighbors' indegree; enqueue any neighbor reaching 0.",
      },
    ],
    keyTakeaways: [
      "If processed count < V, the directed graph contains a cycle.",
      "Dijkstra runs in O(E log V) for non-negative weights.",
    ],
    commonPitfalls: [
      "Reversing edge direction when reading `[course, prereq]` pairs.",
      "Using Dijkstra when edges can have negative weights.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.List;

class Solution {
    public boolean canFinish(int numCourses, int[][] prerequisites) {
        List<List<Integer>> adj = new ArrayList<>();
        for (int i = 0; i < numCourses; i++) {
            adj.add(new ArrayList<>());
        }
        int[] indegree = new int[numCourses];
        for (int[] edge : prerequisites) {
            int course = edge[0], pre = edge[1];
            adj.get(pre).add(course);
            indegree[course]++;
        }

        Deque<Integer> q = new ArrayDeque<>();
        for (int i = 0; i < numCourses; i++) {
            if (indegree[i] == 0) {
                q.offer(i);
            }
        }

        int taken = 0;
        while (!q.isEmpty()) {
            int curr = q.poll();
            taken++;
            for (int nxt : adj.get(curr)) {
                if (--indegree[nxt] == 0) {
                    q.offer(nxt);
                }
            }
        }
        return taken == numCourses;
    }
}`,
    },
    timeComplexity: "O(V + E) / O(E log V)",
    spaceComplexity: "O(V + E)",
    orderIndex: 22,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "disjoint-set-union",
    slug: "disjoint-set-union",
    title: "Disjoint Set Union (Union-Find)",
    category: "Graphs & DSU",
    summary: "Merge groups dynamically and detect undirected cycles in nearly O(1) per operation.",
    intuition: "When two companies merge, one CEO reports to the other; path compression lets every worker jump directly to the top CEO next time.",
    overview:
      "Disjoint Set Union (DSU) maintains disjoint groups using `int[] parent` and `int[] rank` arrays. `find(x)` flattens paths toward the root representative, while `union(a, b)` attaches the shorter tree under the taller one.",
    whyUseful:
      "Tracks connected components dynamically as edges arrive and flags undirected cycle edges immediately without re-running DFS.",
    workedExample: {
      title: "Detecting redundant edge in triangle [[1,2],[1,3],[2,3]]",
      input: "edges = [[1,2], [1,3], [2,3]]",
      trace: [
        "union(1, 2): roots 1 != 2 -> merge -> parent[2]=1",
        "union(1, 3): roots 1 != 3 -> merge -> parent[3]=1",
        "union(2, 3): find(2)=1 == find(3)=1 -> already connected! Return [2,3].",
      ],
      output: "[2, 3]",
    },
    whenToUse: [
      "Undirected edges arrive dynamically and you ask 'are A and B connected?' or 'which edge forms a cycle?'.",
      "Counting connected provinces/components or implementing Kruskal's MST.",
    ],
    diagramType: "dsu",
    walkthroughSteps: [
      {
        title: "Path compression inside find(x)",
        detail: "Recursively assign `parent[x] = find(parent[x]);` when `parent[x] != x`.",
      },
      {
        title: "Union by rank",
        detail: "Compare roots `ra = find(a)` and `rb = find(b)`. If equal, return false (cycle); else attach smaller rank under larger.",
      },
    ],
    keyTakeaways: [
      "Path compression + union by rank runs in amortized O(α(n)) ≈ O(1).",
      "`union(a, b)` returning false detects undirected cycles cleanly.",
    ],
    commonPitfalls: [
      "Connecting `parent[a] = b` instead of connecting their roots `ra` and `rb`.",
    ],
    codeSnippets: {
      java: `class UnionFind {
    private final int[] parent;
    private final int[] rank;

    public UnionFind(int n) {
        parent = new int[n];
        rank = new int[n];
        for (int i = 0; i < n; i++) {
            parent[i] = i;
        }
    }

    public int find(int x) {
        if (parent[x] != x) {
            parent[x] = find(parent[x]);
        }
        return parent[x];
    }

    public boolean union(int a, int b) {
        int ra = find(a);
        int rb = find(b);
        if (ra == rb) {
            return false;
        }
        if (rank[ra] < rank[rb]) {
            int tmp = ra;
            ra = rb;
            rb = tmp;
        }
        parent[rb] = ra;
        if (rank[ra] == rank[rb]) {
            rank[ra]++;
        }
        return true;
    }
}`,
    },
    timeComplexity: "O(α(n)) ≈ O(1) per op",
    spaceComplexity: "O(n)",
    orderIndex: 23,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "greedy-algorithms",
    slug: "greedy-algorithms",
    title: "Greedy Choices & Interval Scheduling",
    category: "DP & Greedy",
    summary: "Pick the locally best option (such as earliest ending interval) when no future trade-off can beat it.",
    intuition: "To fit the most meetings into one room, always pick the meeting that finishes earliest so the room opens up as soon as possible.",
    overview:
      "Greedy algorithms commit to the best immediate choice without backtracking. Sorting intervals with `Arrays.sort(intervals, (a, b) -> Integer.compare(a[0], b[0]))` handles merging overlaps, sorting by `a[1]` maximizes non-overlapping intervals, and Kadane's algorithm discards negative subarray prefixes.",
    whyUseful:
      "Achieves O(n) or O(n log n) solutions without building a full Dynamic Programming table.",
    workedExample: {
      title: "Maximum Subarray (Kadane's) on [-2, 1, -3, 4, -1, 2]",
      input: "nums = [-2, 1, -3, 4, -1, 2]",
      trace: [
        "-2 -> curr=-2, best=-2",
        "1  -> curr=Math.max(1, -2+1)=1, best=1 (dropped negative prefix!)",
        "-3 -> curr=-2, best=1",
        "4  -> curr=4, best=4",
        "-1 -> curr=3, best=4; then 2 -> curr=5, best=5",
      ],
      output: "5 (subarray [4, -1, 2])",
    },
    whenToUse: [
      "Intervals problem (merge, schedule, remove minimum overlaps) after sorting by start or end.",
      "Optimization where discarding a worse prefix strictly helps (Kadane's, Jump Game reachability).",
    ],
    diagramType: "greedy_intervals",
    walkthroughSteps: [
      {
        title: "Choose the right interval sort key",
        detail: "Sort by `start` (`a[0]`) to merge overlaps; sort by `end` (`a[1]`) when picking non-overlapping intervals.",
      },
      {
        title: "Sanity-check with a small counterexample",
        detail: "Verify whether an early greedy choice could block a better later combination (if yes, use DP instead).",
      },
    ],
    keyTakeaways: [
      "Kadane's resets `curr = Math.max(num, curr + num)` in O(1) space.",
      "Interval scheduling sorts by finish time ascending with `Integer.compare`.",
    ],
    commonPitfalls: [
      "Sorting by start time instead of end time on Non-overlapping Intervals.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int maxSubArray(int[] nums) {
        int curr = nums[0];
        int best = nums[0];
        for (int i = 1; i < nums.length; i++) {
            curr = Math.max(nums[i], curr + nums[i]);
            best = Math.max(best, curr);
        }
        return best;
    }
}`,
    },
    timeComplexity: "O(n) / O(n log n)",
    spaceComplexity: "O(1) to O(n)",
    orderIndex: 24,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "dynamic-programming",
    slug: "dynamic-programming-1d-2d",
    title: "Dynamic Programming: Memoization, Tabulation, 1D & 2D",
    category: "DP & Greedy",
    summary: "Save answers to overlapping subproblems instead of recomputing them exponentially.",
    intuition: "If someone asks for 1+1+1+1+1 (=5) and then writes '+ 1', you remember 5 and say 6 instead of recounting from scratch.",
    overview:
      "Dynamic Programming applies when optimal answers build from optimal sub-answers that overlap repeatedly. Define what `dp[i]` means in plain words, write the recurrence transition and base cases, then compute top-down (memoization with `Integer[]` or `HashMap`) or bottom-up (tabulation `int[]`).",
    whyUseful:
      "Reduces exponential O(2ⁿ) recursive searches down to fast polynomial O(n) or O(n²) table scans.",
    workedExample: {
      title: "House Robber on [2, 7, 9, 3]",
      input: "nums = [2, 7, 9, 3]",
      trace: [
        "Start: rob1=0, rob2=0",
        "House 2: best=Math.max(0, 2+0)=2  -> rob1=0, rob2=2",
        "House 7: best=Math.max(2, 7+0)=7  -> rob1=2, rob2=7",
        "House 9: best=Math.max(7, 9+2)=11 -> rob1=7, rob2=11",
        "House 3: best=Math.max(11, 3+7)=11 -> return 11",
      ],
      output: "11 (houses 2 + 9)",
    },
    whenToUse: [
      "Asked for 'number of ways', 'minimum/maximum cost', or 'can we reach target' where greedy counterexamples fail.",
      "Choices at index i depend on solutions at i - 1, i - 2, or two string prefixes (i, j).",
    ],
    diagramType: "dp_table",
    walkthroughSteps: [
      {
        title: "Write the state definition first",
        detail: "Example: `dp[i]` = max loot considering houses `0..i`.",
      },
      {
        title: "Write transition and base case",
        detail: "`dp[i] = Math.max(dp[i - 1], nums[i] + dp[i - 2])` (skip vs rob).",
      },
      {
        title: "Compress memory when possible",
        detail: "When `dp[i]` only reads `i - 1` and `i - 2`, keep two variables (`rob1`, `rob2`) in O(1) space.",
      },
    ],
    keyTakeaways: [
      "Top-Down = Recursion + Cache (`Integer[] memo`); Bottom-Up = Loop filling `int[] dp`.",
      "Never code loops before stating what `dp[state]` represents.",
    ],
    commonPitfalls: [
      "Allocating size n instead of n + 1 when index 0 represents empty input or amount 0.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int rob(int[] nums) {
        int rob1 = 0;
        int rob2 = 0;
        for (int money : nums) {
            int best = Math.max(rob2, money + rob1);
            rob1 = rob2;
            rob2 = best;
        }
        return rob2;
    }
}`,
    },
    timeComplexity: "O(n) 1D / O(m·n) 2D",
    spaceComplexity: "O(1) to O(m·n)",
    orderIndex: 25,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "dynamic-programming",
    slug: "knapsack-and-subsequences",
    title: "Knapsack & Subsequence DP Patterns",
    category: "DP & Greedy",
    summary: "Solve subset-sum (0/1 Knapsack), unbounded Coin Change, and 2D Longest Common Subsequence tables.",
    intuition: "In 0/1 Knapsack each item is used at most once, so fill capacities backward; in Coin Change coins are unlimited, so fill amounts forward.",
    overview:
      "Knapsack DP tracks whether/how a target sum is reached using a set of items. 2D Subsequence DP aligns prefixes `s1.substring(0, i)` and `s2.substring(0, j)` by matching characters (`1 + dp[i - 1][j - 1]`) or skipping one character (`Math.max(dp[i - 1][j], dp[i][j - 1])`).",
    whyUseful:
      "Covers the two largest intermediate DP problem families: target-sum partitions/coins and string similarity.",
    workedExample: {
      title: "Coin Change for coins = [1, 2, 5], amount = 6",
      input: "coins = [1, 2, 5], amount = 6",
      trace: [
        "dp[0]=0; dp[1]=1 (1); dp[2]=1 (2); dp[3]=2 (2+1)",
        "dp[4]=2 (2+2); dp[5]=1 (5); dp[6]=Math.min(1+dp[5], Math.min(1+dp[4], 1+dp[1])) = 2 (5+1)",
      ],
      output: "2 coins",
    },
    whenToUse: [
      "Choosing items/coins to hit an exact target sum (0/1 subset vs unlimited reuse).",
      "Comparing two strings for longest common subsequence or edit steps.",
    ],
    diagramType: "knapsack",
    walkthroughSteps: [
      {
        title: "Pick loop direction carefully for 1D Knapsack",
        detail: "Iterate downward (`for (int t = target; t >= num; t--)`) for 0/1 Knapsack; upward (`for (int a = coin; a <= amount; a++)`) for Unbounded.",
      },
      {
        title: "Build new int[m + 1][n + 1] for 2D string DP",
        detail: "Row 0 and column 0 represent empty prefixes initialized to 0 automatically in Java.",
      },
    ],
    keyTakeaways: [
      "0/1 Knapsack loops capacity backward; Unbounded loops forward.",
      "2D LCS transitions: match -> `1 + diag`, mismatch -> `Math.max(top, left)`.",
    ],
    commonPitfalls: [
      "Looping capacity forward in 0/1 Knapsack and accidentally reusing the same element multiple times.",
    ],
    codeSnippets: {
      java: `import java.util.Arrays;

class Solution {
    public int coinChange(int[] coins, int amount) {
        int[] dp = new int[amount + 1];
        Arrays.fill(dp, amount + 1);
        dp[0] = 0;
        for (int a = 1; a <= amount; a++) {
            for (int coin : coins) {
                if (coin <= a) {
                    dp[a] = Math.min(dp[a], 1 + dp[a - coin]);
                }
            }
        }
        return dp[amount] > amount ? -1 : dp[amount];
    }
}`,
    },
    timeComplexity: "O(n · target) / O(m · n)",
    spaceComplexity: "O(target) / O(m · n)",
    orderIndex: 26,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "tries",
    slug: "tries-prefix-trees",
    title: "Tries (Prefix Trees)",
    category: "Specialized & Advanced",
    summary: "Store words character-by-character along tree paths for O(L) prefix search and wildcard lookup.",
    intuition: "Share common hallways: 'cat', 'car', and 'cart' all walk down 'c -> a', with an end-of-word marker wherever a full word finishes.",
    overview:
      "A Trie stores strings as paths from a root `TrieNode` where each edge represents a character and each node tracks a `boolean isEnd` flag. Inserting or querying a word takes time proportional only to word length L.",
    whyUseful:
      "Powers autocomplete, prefix matching, wildcard dictionary search, and fast word-board pruning.",
    workedExample: {
      title: "Inserting 'app' then 'apple', querying startsWith('ap') and search('ap')",
      input: 'insert("app"), insert("apple")',
      trace: [
        "Walk 'a' -> 'p' -> 'p' (isEnd=true) -> 'l' -> 'e' (isEnd=true)",
        'startsWith("ap"): reaches \'p\' node -> true',
        'search("ap"): reaches \'p\' node, but isEnd is false -> false',
      ],
      output: "startsWith=true, search=false",
    },
    whenToUse: [
      "Asked to design autocomplete, prefix search, word dictionary with '.' wildcards, or match many words on a grid.",
    ],
    diagramType: "trie",
    walkthroughSteps: [
      {
        title: "Define TrieNode with HashMap (or TrieNode[26]) and boolean isEnd",
        detail: "Use `TrieNode[26]` for lowercase-only speed or `Map<Character, TrieNode>` for arbitrary Unicode characters.",
      },
      {
        title: "Check isEnd only for exact search",
        detail: "Prefix queries (`startsWith`) return true as soon as all characters exist in the path.",
      },
    ],
    keyTakeaways: [
      "Insert, exact search, and prefix search all run in O(L) time.",
      "`isEnd` separates complete words from prefixes.",
    ],
    commonPitfalls: [
      "Forgetting to check `node.isEnd` in `search()`, causing prefixes to count as full words.",
    ],
    codeSnippets: {
      java: `import java.util.HashMap;
import java.util.Map;

class Trie {
    private static class TrieNode {
        Map<Character, TrieNode> children = new HashMap<>();
        boolean isEnd = false;
    }

    private final TrieNode root = new TrieNode();

    public void insert(String word) {
        TrieNode node = root;
        for (int i = 0; i < word.length(); i++) {
            node = node.children.computeIfAbsent(word.charAt(i), k -> new TrieNode());
        }
        node.isEnd = true;
    }

    public boolean search(String word) {
        TrieNode node = walk(word);
        return node != null && node.isEnd;
    }

    public boolean startsWith(String prefix) {
        return walk(prefix) != null;
    }

    private TrieNode walk(String s) {
        TrieNode node = root;
        for (int i = 0; i < s.length(); i++) {
            node = node.children.get(s.charAt(i));
            if (node == null) {
                return null;
            }
        }
        return node;
    }
}`,
    },
    timeComplexity: "O(L) per operation",
    spaceComplexity: "O(total chars)",
    orderIndex: 27,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "bit-manipulation",
    slug: "bit-manipulation",
    title: "Bit Manipulation & XOR Patterns",
    category: "Specialized & Advanced",
    summary: "Use XOR cancellation, unsigned shifts, and n & (n - 1) bit-clearing for O(1)-space solutions.",
    intuition: "XOR acts like toggling a light switch twice: flipping the same number twice cancels to 0 (`x ^ x = 0`), leaving any unpaired value alone.",
    overview:
      "Bitwise operators inspect and manipulate binary bits directly. Essential identities include `x ^ x = 0`, `x ^ 0 = x`, `(n & 1)` for parity, and `n & (n - 1)` to clear the lowest set 1-bit. In Java, `int` is fixed 32-bit signed two's complement—use `>>>` for logical unsigned right shift.",
    whyUseful:
      "Finds unique unpaired elements in O(1) memory, counts bits in O(set bits), and represents small subsets as integer bitmasks.",
    workedExample: {
      title: "Finding the single unpaired number in [4, 1, 2, 1, 2]",
      input: "nums = [4, 1, 2, 1, 2]",
      trace: [
        "0 ^ 4 = 4",
        "4 ^ 1 ^ 2 ^ 1 ^ 2 = 4 ^ (1^1) ^ (2^2) = 4 ^ 0 ^ 0 = 4",
      ],
      output: "4",
    },
    whenToUse: [
      "Every number appears twice except one (or missing number 0..n), and O(1) space is required.",
      "Counting 1-bits, testing powers of two (`n > 0 && (n & (n - 1)) == 0`), or bitmask states.",
    ],
    diagramType: "bit_ops",
    walkthroughSteps: [
      {
        title: "XOR all elements for single-unique tasks",
        detail: "Start with `int acc = 0;` and compute `acc ^= num;`.",
      },
      {
        title: "Use `n & (n - 1)` to drop the lowest 1-bit",
        detail: "Each loop iteration strips one set bit until `n == 0`.",
      },
    ],
    keyTakeaways: [
      "`x ^ x = 0` and `x ^ 0 = x`.",
      "`n & (n - 1)` clears the lowest set bit (even for negative `int`s).",
    ],
    commonPitfalls: [
      "Omitting parentheses around bitwise checks: `==` binds tighter than `&`, so write `(n & 1) == 0`.",
      "Using signed shift `>>` instead of unsigned shift `>>>` when shifting negative 32-bit `int` values.",
    ],
    codeSnippets: {
      java: `class Solution {
    public int singleNumber(int[] nums) {
        int acc = 0;
        for (int num : nums) {
            acc ^= num;
        }
        return acc;
    }

    public int countOnes(int n) {
        int count = 0;
        while (n != 0) {
            n &= (n - 1);
            count++;
        }
        return count;
    }
}`,
    },
    timeComplexity: "O(1) to O(n)",
    spaceComplexity: "O(1)",
    orderIndex: 28,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "advanced-topics",
    slug: "segment-trees-and-fenwick",
    title: "Fenwick Trees (BIT) & Dynamic Prefix Sums",
    category: "Specialized & Advanced",
    summary: "Handle point updates and range sum queries in O(log n) using compact 1-indexed bit jumps.",
    intuition: "Plain prefix sums query fast (O(1)) but update slowly (O(n)); a Fenwick Tree stores overlapping power-of-two blocks so both update and query take O(log n).",
    overview:
      "A Fenwick Tree (Binary Indexed Tree) maintains 1-indexed prefix sums in O(n) space by jumping via the lowest set bit `i & -i`. It is shorter and faster to write than a Segment Tree whenever the operation is invertible (like sums or frequencies).",
    whyUseful:
      "Essential for mutable prefix sums, coordinate-compressed inversion counts, and counting smaller elements after self.",
    workedExample: {
      title: "Updating index 1 from 3 -> 5 in [1, 3, 5] and querying sum(0..2)",
      input: "nums = [1, 3, 5], update(1, 5), sumRange(0, 2)",
      trace: [
        "Initial sum(0..2) = 9.",
        "delta = 5 - 3 = +2; Fenwick adds +2 at 1-based idx 2 -> idx 4 (if <= n).",
        "sumRange(0, 2) = prefix(3) = bit[3] + bit[2] = 5 + 6 = 11.",
      ],
      output: "11",
    },
    whenToUse: [
      "Array values undergo point updates interleaved with frequent range sum/frequency queries.",
      "Counting inversions or smaller elements after self dynamically.",
    ],
    diagramType: "segment_tree",
    walkthroughSteps: [
      {
        title: "Keep Fenwick Tree 1-indexed",
        detail: "Use `int i = index + 1;` so `i & -i` is never stuck at 0.",
      },
      {
        title: "Propagate updates up (`i += i & -i`), queries down (`i -= i & -i`)",
        detail: "Each loop takes at most `log2(n)` bit jumps.",
      },
    ],
    keyTakeaways: [
      "Both point updates and prefix queries run in O(log n) with only O(n) memory.",
      "Use a Segment Tree instead when you need non-invertible queries like range min or max.",
    ],
    commonPitfalls: [
      "Using 0-based indexing in a Fenwick Tree (`0 & -0 == 0` loops forever).",
    ],
    codeSnippets: {
      java: `class FenwickTree {
    private final int n;
    private final int[] nums;
    private final int[] bit;

    public FenwickTree(int[] input) {
        this.n = input.length;
        this.nums = new int[n];
        this.bit = new int[n + 1];
        for (int i = 0; i < n; i++) {
            update(i, input[i]);
        }
    }

    public void update(int index, int val) {
        int delta = val - nums[index];
        nums[index] = val;
        for (int i = index + 1; i <= n; i += i & -i) {
            bit[i] += delta;
        }
    }

    private int prefix(int index) {
        int total = 0;
        for (int i = index + 1; i > 0; i -= i & -i) {
            total += bit[i];
        }
        return total;
    }

    public int sumRange(int left, int right) {
        return prefix(right) - (left > 0 ? prefix(left - 1) : 0);
    }
}`,
    },
    timeComplexity: "O(log n) update & query",
    spaceComplexity: "O(n)",
    orderIndex: 29,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "advanced-topics",
    slug: "segment-trees-range-queries",
    title: "Segment Trees for Range Queries",
    category: "Specialized & Advanced",
    summary: "Answer range sum, min, or max queries alongside point updates in O(log n) using a recursive binary tree over array intervals.",
    intuition: "Like a tournament bracket where each parent stores the combined winner (sum, min, or max) of its left and right halves—updating one leaf only recalculates its O(log n) ancestors.",
    overview:
      "A Segment Tree stores an array's hierarchical halves inside `int[] tree = new int[4 * n]`. Node `node` covers `[l, r]`, with left child `2 * node` covering `[l, mid]` and right child `2 * node + 1` covering `[mid + 1, r]`. Unlike Fenwick Trees, Segment Trees directly support non-invertible operations such as range minimum and maximum.",
    whyUseful:
      "Powers range-max DP speedups (Longest Increasing Subsequence II), dynamic range minimum queries, and lazy-propagation range updates.",
    workedExample: {
      title: "Querying sum(1..3) on [2, 5, 1, 4]",
      input: "nums = [2, 5, 1, 4], query(1, 3)",
      trace: [
        "Root node 1 [0..3] = 12 splits into node 2 [0..1] = 7 and node 3 [2..3] = 5",
        "Query [1..3] vs node 2 [0..1]: partial overlap -> recurse left [0..0] (0) + right [1..1] (5)",
        "Query [1..3] vs node 3 [2..3]: fully covered! Return 5 immediately",
        "Combine 5 + 5 = 10 (5 + 1 + 4)",
      ],
      output: "10",
    },
    whenToUse: [
      "Point updates mixed with range minimum, range maximum, range GCD, or range sum queries.",
      "Speeding up DP transitions that query the best value across a contiguous index/value interval.",
    ],
    diagramType: "segment_tree",
    walkthroughSteps: [
      {
        title: "Build bottom-up in O(n)",
        detail: "Allocate `new int[4 * n]` (for `n > 0`). Leaves store `nums[l]`; parents combine `tree[2 * node]` and `tree[2 * node + 1]`.",
      },
      {
        title: "Handle 3 overlap cases in query(node, l, r, ql, qr)",
        detail: "No overlap -> return identity (0 for sum, `Integer.MIN_VALUE` for max); full overlap -> return `tree[node]`; partial -> merge both children.",
      },
    ],
    keyTakeaways: [
      "Allocating `4 * n` prevents index-out-of-bounds for any non-power-of-two array size.",
      "Swap `+` for `Math.max` (identity `Integer.MIN_VALUE`) or `Math.min` (identity `Integer.MAX_VALUE`) effortlessly.",
    ],
    commonPitfalls: [
      "Allocating only `2 * n` for a recursive 1-indexed Segment Tree (can overflow for non-power-of-two sizes).",
      "Forgetting to return the neutral identity value (`0` for sum, `Integer.MIN_VALUE` for max) on disjoint segments.",
    ],
    codeSnippets: {
      java: `class SegmentTree {
    private final int n;
    private final int[] tree;

    public SegmentTree(int[] nums) {
        this.n = nums.length;
        this.tree = new int[4 * Math.max(1, n)];
        if (n > 0) {
            build(1, 0, n - 1, nums);
        }
    }

    private void build(int node, int l, int r, int[] nums) {
        if (l == r) {
            tree[node] = nums[l];
            return;
        }
        int mid = l + (r - l) / 2;
        build(2 * node, l, mid, nums);
        build(2 * node + 1, mid + 1, r, nums);
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    public void update(int idx, int val) {
        update(1, 0, n - 1, idx, val);
    }

    private void update(int node, int l, int r, int idx, int val) {
        if (l == r) {
            tree[node] = val;
            return;
        }
        int mid = l + (r - l) / 2;
        if (idx <= mid) {
            update(2 * node, l, mid, idx, val);
        } else {
            update(2 * node + 1, mid + 1, r, idx, val);
        }
        tree[node] = tree[2 * node] + tree[2 * node + 1];
    }

    public int query(int ql, int qr) {
        return query(1, 0, n - 1, ql, qr);
    }

    private int query(int node, int l, int r, int ql, int qr) {
        if (qr < l || r < ql) {
            return 0;
        }
        if (ql <= l && r <= qr) {
            return tree[node];
        }
        int mid = l + (r - l) / 2;
        return query(2 * node, l, mid, ql, qr)
            + query(2 * node + 1, mid + 1, r, ql, qr);
    }
}`,
    },
    timeComplexity: "O(n) build, O(log n) update & query",
    spaceComplexity: "O(n)",
    orderIndex: 30,
    readTimeMinutes: 6,
  },
  {
    stageSlug: "advanced-topics",
    slug: "advanced-graph-algorithms",
    title: "Bellman-Ford & Hop-Limited Shortest Paths",
    category: "Specialized & Advanced",
    summary: "Solve K-stop and negative-edge shortest paths using snapshot wave relaxations.",
    intuition: "Bellman-Ford relaxes flight routes wave by wave from a copy of the prior round so a 1-stop round never cheats into chaining 2 stops.",
    overview:
      "Bellman-Ford runs K + 1 relaxation rounds over all directed edges using `Arrays.copyOf(dist, n)` from the prior round. Running V - 1 rounds handles negative edge weights (and one extra round detects negative cycles); Floyd-Warshall solves all-pairs shortest paths in O(V³) for small graphs.",
    whyUseful:
      "Solves shortest paths with hop limits or negative weights where plain Dijkstra's greedy settlement fails.",
    workedExample: {
      title: "1-stop flight check from 0 -> 2 via 0->1 ($100), 1->2 ($100), 0->2 ($500)",
      input: "k = 1 stop, src = 0, dst = 2",
      trace: [
        "Round 0 (0 stops / 1 edge): dist=[0, 100, 500]",
        "Round 1 (1 stop / 2 edges): relax 1->2 from prior dist[1]=100 -> dist[2] = Math.min(500, 100+100) = 200",
      ],
      output: "$200",
    },
    whenToUse: [
      "'Cheapest path within at most K stops' or graphs with negative edge weights -> Bellman-Ford.",
      "Small graph (n <= 100) asking for shortest paths between EVERY pair of nodes -> Floyd-Warshall.",
    ],
    diagramType: "mst_bellman",
    walkthroughSteps: [
      {
        title: "Copy dist before each Bellman-Ford wave",
        detail: "Read from `dist` and write into `int[] next = Arrays.copyOf(dist, n);` so each round adds at most 1 edge.",
      },
      {
        title: "Guard against INF overflow",
        detail: "Check `dist[u] != INF` before computing `dist[u] + price`.",
      },
    ],
    keyTakeaways: [
      "Bellman-Ford snapshot prevents chaining multiple hops in one round.",
      "Use `Integer.MAX_VALUE / 2` as safe `INF` in Java.",
    ],
    commonPitfalls: [
      "Modifying `dist` in-place during Bellman-Ford when restricted to K stops.",
      "Adding edge weights to `Integer.MAX_VALUE` directly (overflows to negative—check `dist[u] != INF` first).",
    ],
    codeSnippets: {
      java: `import java.util.Arrays;

class Solution {
    public int findCheapestPrice(int n, int[][] flights, int src, int dst, int k) {
        final int INF = Integer.MAX_VALUE / 2;
        int[] dist = new int[n];
        Arrays.fill(dist, INF);
        dist[src] = 0;

        for (int step = 0; step <= k; step++) {
            int[] next = Arrays.copyOf(dist, n);
            for (int[] flight : flights) {
                int u = flight[0], v = flight[1], price = flight[2];
                if (dist[u] != INF && dist[u] + price < next[v]) {
                    next[v] = dist[u] + price;
                }
            }
            dist = next;
        }
        return dist[dst] == INF ? -1 : dist[dst];
    }
}`,
    },
    timeComplexity: "O(K · E) BF / O(V³) FW",
    spaceComplexity: "O(V + E)",
    orderIndex: 31,
    readTimeMinutes: 5,
  },
  {
    stageSlug: "advanced-topics",
    slug: "minimum-spanning-trees-prim-kruskal",
    title: "Minimum Spanning Trees: Prim & Kruskal",
    category: "Specialized & Advanced",
    summary: "Connect all vertices with minimum total edge cost using Prim's priority queue or Kruskal's Union-Find.",
    intuition: "To wire isolated islands with the cheapest bridges, Kruskal sorts every possible bridge and skips any that form a loop; Prim grows one connected island outward by always grabbing the cheapest outgoing bridge.",
    overview:
      "A Minimum Spanning Tree (MST) connects all V vertices of a weighted undirected graph using exactly V - 1 acyclic edges of smallest total weight. Kruskal sorts edges by weight with `Integer.compare` and merges components via Union-Find. Prim grows from vertex 0 using a `PriorityQueue<int[]>` Min Heap and a `boolean[] visited` array.",
    whyUseful:
      "Minimizes total connection cost for networks, roads, and 2D Manhattan point graphs (such as Min Cost to Connect All Points).",
    workedExample: {
      title: "Kruskal MST on 3 nodes with edges (0,1,4), (1,2,2), (0,2,3)",
      input: "V = 3, edges = [(0,1,4), (1,2,2), (0,2,3)]",
      trace: [
        "Sort edges by weight: (1,2,2), (0,2,3), (0,1,4)",
        "Take (1,2,2): union(1,2) merges -> cost = 2, edgesUsed = 1",
        "Take (0,2,3): union(0,2) merges -> cost = 5, edgesUsed = 2 (== V - 1, stop!)",
      ],
      output: "Total MST cost = 5",
    },
    whenToUse: [
      "Sparse edge list given explicitly -> Kruskal's (`Arrays.sort` + Union-Find).",
      "Dense or complete graph (e.g., all pairwise distances between 2D points) -> Prim's (`PriorityQueue` or O(V²) array).",
    ],
    diagramType: "mst_bellman",
    walkthroughSteps: [
      {
        title: "Sort edges safely for Kruskal",
        detail: "Use `Arrays.sort(edges, (a, b) -> Integer.compare(a[2], b[2]));` and add weight only when `uf.union(u, v)` returns true.",
      },
      {
        title: "Skip already-visited nodes in Prim",
        detail: "When polling `{cost, u}` from the Min Heap, `if (visited[u]) continue;` before adding `cost` and pushing unvisited neighbors.",
      },
    ],
    keyTakeaways: [
      "Any connected MST on V nodes contains exactly V - 1 edges.",
      "Both algorithms run in O(E log E) / O(E log V) on general graphs; stop early once V nodes / V - 1 edges are connected.",
    ],
    commonPitfalls: [
      "Marking `visited[v] = true` on `offer` instead of `poll` in Prim's algorithm (can lock in a suboptimal heavy edge).",
      "Using `(a, b) -> a[2] - b[2]` instead of `Integer.compare(a[2], b[2])` when sorting large or negative weights.",
    ],
    codeSnippets: {
      java: `import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.PriorityQueue;

class Solution {
    private static class UnionFind {
        private final int[] parent;
        UnionFind(int n) {
            parent = new int[n];
            for (int i = 0; i < n; i++) parent[i] = i;
        }
        int find(int x) {
            return parent[x] == x ? x : (parent[x] = find(parent[x]));
        }
        boolean union(int a, int b) {
            int ra = find(a), rb = find(b);
            if (ra == rb) return false;
            parent[rb] = ra;
            return true;
        }
    }

    public int kruskalMST(int n, int[][] edges) {
        Arrays.sort(edges, (a, b) -> Integer.compare(a[2], b[2]));
        UnionFind uf = new UnionFind(n);
        int total = 0, used = 0;
        for (int[] e : edges) {
            if (uf.union(e[0], e[1])) {
                total += e[2];
                if (++used == n - 1) break;
            }
        }
        return total;
    }

    public int primMST(int n, int[][] edges) {
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(new int[] { e[1], e[2] });
            adj.get(e[1]).add(new int[] { e[0], e[2] });
        }
        boolean[] visited = new boolean[n];
        PriorityQueue<int[]> pq = new PriorityQueue<>((a, b) -> Integer.compare(a[0], b[0]));
        pq.offer(new int[] { 0, 0 }); // {cost, node}
        int total = 0, seen = 0;
        while (!pq.isEmpty() && seen < n) {
            int[] curr = pq.poll();
            int cost = curr[0], u = curr[1];
            if (visited[u]) continue;
            visited[u] = true;
            total += cost;
            seen++;
            for (int[] nxt : adj.get(u)) {
                if (!visited[nxt[0]]) pq.offer(new int[] { nxt[1], nxt[0] });
            }
        }
        return total;
    }
}`,
    },
    timeComplexity: "O(E log E) Kruskal / O(E log V) Prim",
    spaceComplexity: "O(V + E)",
    orderIndex: 32,
    readTimeMinutes: 7,
  },
];
