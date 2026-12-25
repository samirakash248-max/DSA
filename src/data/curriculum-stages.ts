import type { DifficultyBand } from "@/types/database";

export interface SeedStage {
  slug: string;
  title: string;
  subtitle: string;
  description: string;
  phase: string;
  subtopics: string[];
  orderIndex: number;
  estimatedHours: number;
  difficultyBand: DifficultyBand;
  prerequisiteSlugs: string[];
}

export const SEED_STAGES: SeedStage[] = [
  {
    slug: "fundamentals",
    title: "Fundamentals",
    subtitle: "Complexity analysis and recursive thinking before coding",
    description:
      "Start here to understand how algorithms scale using Big-O time and space complexity, and build confidence tracing simple recursive call stacks.",
    phase: "Phase 1: Foundations",
    subtopics: ["Time complexity", "Space complexity", "Big O", "Recursion basics"],
    orderIndex: 1,
    estimatedHours: 3,
    difficultyBand: "beginner",
    prerequisiteSlugs: [],
  },
  {
    slug: "arrays",
    title: "Arrays",
    subtitle: "Linear scans, prefix sums, two pointers, and sliding windows",
    description:
      "Master contiguous memory operations and turn O(n²) brute-force array loops into O(n) single passes using prefix sums, converging pointers, and sliding windows.",
    phase: "Phase 1: Foundations",
    subtopics: ["Traversal", "Prefix sums", "Two pointers", "Sliding window"],
    orderIndex: 2,
    estimatedHours: 6,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["fundamentals"],
  },
  {
    slug: "strings",
    title: "Strings",
    subtitle: "Character frequency counting, palindromes, and anagrams",
    description:
      "Apply array scanning and character counting patterns to text processing, palindromic symmetry checks, anagram signatures, and substring windows.",
    phase: "Phase 1: Foundations",
    subtopics: ["Frequency counting", "Palindromes", "Anagrams"],
    orderIndex: 3,
    estimatedHours: 4,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["arrays"],
  },
  {
    slug: "hashing",
    title: "Hashing",
    subtitle: "O(1) lookups with hash maps, hash sets, and frequency maps",
    description:
      "Trade space for speed using Hash Sets for membership tests and Hash Maps for complement lookups, frequency counting, and grouping.",
    phase: "Phase 1: Foundations",
    subtopics: ["Hash maps", "Hash sets", "Frequency maps"],
    orderIndex: 4,
    estimatedHours: 4,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["arrays"],
  },
  {
    slug: "sorting",
    title: "Sorting",
    subtitle: "Compare quadratic sorts with divide-and-conquer O(n log n) sorts",
    description:
      "Learn how sorting enables fast searching and interval sweeps, and understand how Merge Sort, Quicksort, and in-place partitioning work under the hood.",
    phase: "Phase 2: Linear Structures & Search",
    subtopics: ["Basic sorting", "Merge sort", "Quicksort"],
    orderIndex: 5,
    estimatedHours: 4,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["fundamentals"],
  },
  {
    slug: "binary-search",
    title: "Binary Search",
    subtitle: "Logarithmic search, boundary finding, and searching answer spaces",
    description:
      "Halve sorted arrays and monotonic feasibility spaces cleanly without off-by-one bugs—finding exact matches, lower/upper boundaries, and optimal capacities.",
    phase: "Phase 2: Linear Structures & Search",
    subtopics: ["Standard search", "Boundaries", "Binary search on answers"],
    orderIndex: 6,
    estimatedHours: 5,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["sorting", "arrays"],
  },
  {
    slug: "linked-lists",
    title: "Linked Lists",
    subtitle: "Pointer rewiring, cycle detection, and merging sorted nodes",
    description:
      "Manipulate singly linked nodes safely with dummy sentinel nodes, in-place reversal, Floyd's fast/slow pointers, and sorted list merging.",
    phase: "Phase 2: Linear Structures & Search",
    subtopics: [
      "Singly linked lists",
      "Reversal",
      "Fast and slow pointers",
      "Merging",
    ],
    orderIndex: 7,
    estimatedHours: 5,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["arrays"],
  },
  {
    slug: "stacks",
    title: "Stacks",
    subtitle: "LIFO state matching and O(n) monotonic stack patterns",
    description:
      "Use Last-In-First-Out stacks for nested bracket validation, augmented min-tracking, and Monotonic Stacks for next-greater-element problems.",
    phase: "Phase 2: Linear Structures & Search",
    subtopics: ["Parentheses", "Monotonic stacks"],
    orderIndex: 8,
    estimatedHours: 4,
    difficultyBand: "beginner",
    prerequisiteSlugs: ["arrays"],
  },
  {
    slug: "queues",
    title: "Queues",
    subtitle: "FIFO buffers, double-ended deques, and monotonic queues",
    description:
      "Process streaming windows with FIFO queues and double-ended deques, and master Monotonic Queues for O(n) sliding window extrema.",
    phase: "Phase 2: Linear Structures & Search",
    subtopics: ["Deque", "Monotonic queues"],
    orderIndex: 9,
    estimatedHours: 4,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["stacks"],
  },
  {
    slug: "recursion-backtracking",
    title: "Recursion and Backtracking",
    subtitle: "Systematically explore decision trees for exhaustive search",
    description:
      "Master the Choose-Explore-Unchoose pattern to generate subsets, permutations, and combinations while pruning invalid branches cleanly.",
    phase: "Phase 3: Trees & Recursive Search",
    subtopics: ["Subsets", "Permutations", "Combinations"],
    orderIndex: 10,
    estimatedHours: 6,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["fundamentals", "arrays"],
  },
  {
    slug: "trees",
    title: "Trees",
    subtitle: "Binary tree DFS/BFS traversals, BST invariants, depth, and diameter",
    description:
      "Apply recursive DFS and queue-based BFS to hierarchical trees, compute depths and diameters bottom-up, and leverage Binary Search Tree ordering.",
    phase: "Phase 3: Trees & Recursive Search",
    subtopics: ["Binary trees", "Traversals", "BST", "Depth", "Diameter"],
    orderIndex: 11,
    estimatedHours: 7,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["recursion-backtracking", "queues"],
  },
  {
    slug: "heaps",
    title: "Heaps",
    subtitle: "Priority queues for streaming Top-K and K-way merge problems",
    description:
      "Use Min Heaps and Max Heaps to maintain dynamic extrema in O(log n) per operation, solve Top-K selections, and merge K sorted streams.",
    phase: "Phase 3: Trees & Recursive Search",
    subtopics: ["Priority queues", "Top K problems"],
    orderIndex: 12,
    estimatedHours: 5,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["trees"],
  },
  {
    slug: "graphs",
    title: "Graphs",
    subtitle: "Traversals, cycle checks, topological sort, and shortest paths",
    description:
      "Model grids and networks with adjacency lists, traverse safely with BFS/DFS, order dependencies via Kahn's Topological Sort, and run Dijkstra's shortest path.",
    phase: "Phase 4: Graphs, Greedy & DP",
    subtopics: [
      "BFS",
      "DFS",
      "Cycle detection",
      "Topological sorting",
      "Shortest paths",
    ],
    orderIndex: 13,
    estimatedHours: 8,
    difficultyBand: "advanced",
    prerequisiteSlugs: ["trees", "queues"],
  },
  {
    slug: "disjoint-set-union",
    title: "Disjoint Set Union",
    subtitle: "Near-constant-time dynamic connectivity with Union and Find",
    description:
      "Track connected components and detect undirected cycles efficiently using Union-Find with path compression and union by rank/size.",
    phase: "Phase 4: Graphs, Greedy & DP",
    subtopics: ["Union and find", "Path compression", "Union by rank"],
    orderIndex: 14,
    estimatedHours: 4,
    difficultyBand: "advanced",
    prerequisiteSlugs: ["graphs"],
  },
  {
    slug: "greedy-algorithms",
    title: "Greedy Algorithms",
    subtitle: "Provably optimal local decisions and interval scheduling",
    description:
      "Identify when sorting or maintaining a running local optimum yields a global optimum—covering Kadane's scan, jump reachability, and interval merging.",
    phase: "Phase 4: Graphs, Greedy & DP",
    subtopics: ["Interval scheduling", "Greedy choices"],
    orderIndex: 15,
    estimatedHours: 5,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["sorting"],
  },
  {
    slug: "dynamic-programming",
    title: "Dynamic Programming",
    subtitle: "State transitions from memoization to 1D, 2D, knapsack, and LCS",
    description:
      "Turn exponential recursion into polynomial-time tables by identifying overlapping subproblems across 1D recurrences, 0/1 Knapsack, and 2D subsequence alignment.",
    phase: "Phase 4: Graphs, Greedy & DP",
    subtopics: [
      "Memoization",
      "Tabulation",
      "1D DP",
      "2D DP",
      "Knapsack",
      "Subsequences",
    ],
    orderIndex: 16,
    estimatedHours: 10,
    difficultyBand: "advanced",
    prerequisiteSlugs: ["recursion-backtracking"],
  },
  {
    slug: "tries",
    title: "Tries",
    subtitle: "Prefix trees for fast dictionary lookup, autocomplete, and wildcards",
    description:
      "Store shared string prefixes in compact character trees to insert, search, and match prefix queries in O(word length) time.",
    phase: "Phase 5: Specialized & Advanced",
    subtopics: ["Prefix trees", "Insert & search", "Wildcard DFS"],
    orderIndex: 17,
    estimatedHours: 4,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["trees", "strings"],
  },
  {
    slug: "bit-manipulation",
    title: "Bit Manipulation",
    subtitle: "Bitwise masks, XOR cancellation tricks, and bit counting",
    description:
      "Operate directly on binary representations using AND, OR, XOR, and bit shifts for O(1)-space parity tricks, subset masks, and bit counts.",
    phase: "Phase 5: Specialized & Advanced",
    subtopics: ["Bitwise operators", "XOR patterns", "Bitmasks"],
    orderIndex: 18,
    estimatedHours: 4,
    difficultyBand: "intermediate",
    prerequisiteSlugs: ["fundamentals"],
  },
  {
    slug: "advanced-topics",
    title: "Advanced Topics",
    subtitle: "Range query trees and weighted network optimization",
    description:
      "Tackle competitive-programming and senior interview extensions: Segment Trees and Fenwick Trees (BIT) for mutable range queries, plus MST and Bellman-Ford.",
    phase: "Phase 5: Specialized & Advanced",
    subtopics: [
      "Segment trees",
      "Fenwick trees",
      "Advanced graph algorithms",
    ],
    orderIndex: 19,
    estimatedHours: 8,
    difficultyBand: "advanced",
    prerequisiteSlugs: ["trees", "graphs", "dynamic-programming"],
  },
];
