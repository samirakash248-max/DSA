import { z } from "zod";

export const topicProgressPatchSchema = z.object({
  status: z.enum(["not_started", "in_progress", "completed"]),
});

export const conceptProgressPatchSchema = z
  .object({
    status: z.enum(["not_started", "in_progress", "completed"]).optional(),
    notes: z.string().max(5000, "Notes must be 5,000 characters or fewer.").optional(),
    bookmarked: z.boolean().optional(),
  })
  .refine(
    (val) =>
      val.status !== undefined ||
      val.notes !== undefined ||
      val.bookmarked !== undefined,
    { message: "At least one field must be provided." }
  );

export const questionProgressPatchSchema = z
  .object({
    status: z.enum(["todo", "attempted", "solved", "review"]).optional(),
    confidence: z.number().int().min(1).max(5).nullable().optional(),
    timeSpentMinutes: z.number().int().min(0).max(600).optional(),
    incrementAttempt: z.boolean().optional(),
    solutionLanguage: z
      .enum(["python", "typescript", "java", "cpp"])
      .nullable()
      .optional(),
    notes: z.string().max(5000, "Notes must be 5,000 characters or fewer.").optional(),
    bookmarked: z.boolean().optional(),
  })
  .refine(
    (val) =>
      val.status !== undefined ||
      val.confidence !== undefined ||
      val.timeSpentMinutes !== undefined ||
      val.incrementAttempt !== undefined ||
      val.solutionLanguage !== undefined ||
      val.notes !== undefined ||
      val.bookmarked !== undefined,
    { message: "At least one progress field must be provided." }
  );

export const profileUpdateSchema = z.object({
  fullName: z
    .string()
    .trim()
    .min(1, "Full name is required.")
    .max(80, "Full name must be 80 characters or fewer."),
  username: z
    .string()
    .trim()
    .regex(
      /^[a-zA-Z0-9_-]{3,30}$/,
      "Username must be 3–30 characters using letters, numbers, hyphens, or underscores."
    )
    .nullable()
    .or(z.literal("").transform(() => null))
    .optional(),
  experienceLevel: z.enum(["beginner", "intermediate", "interview_prep"]),
  preferredLanguage: z.enum(["python", "typescript", "java", "cpp"]),
  dailyGoalMinutes: z.coerce
    .number()
    .int()
    .min(10, "Daily goal must be at least 10 minutes.")
    .max(480, "Daily goal cannot exceed 480 minutes."),
  weeklyQuestionTarget: z.coerce
    .number()
    .int()
    .min(1, "Weekly target must be at least 1 question.")
    .max(50, "Weekly target cannot exceed 50 questions."),
  themePreference: z.enum(["system", "light", "dark"]),
});

export const onboardingSchema = z.object({
  experienceLevel: z.enum(["beginner", "intermediate", "interview_prep"]),
  dailyGoalMinutes: z.coerce
    .number()
    .int()
    .min(10, "Daily study target must be at least 10 minutes.")
    .max(480, "Daily study target cannot exceed 480 minutes."),
  weeklyQuestionTarget: z.coerce
    .number()
    .int()
    .min(1, "Weekly target must be at least 1 question.")
    .max(50, "Weekly target cannot exceed 50 questions.")
    .optional(),
  preferredLanguage: z
    .enum(["python", "typescript", "java", "cpp"])
    .optional(),
});

export const resetProgressSchema = z.object({
  confirmation: z.literal("RESET", {
    error: "Type RESET exactly to confirm resetting your progress.",
  }),
});

export const signInSchema = z.object({
  email: z.string().trim().email("Enter an email address in the format you@example.com."),
  password: z.string().min(1, "Enter your password."),
});

export const signUpSchema = z.object({
  fullName: z
    .string()
    .trim()
    .min(1, "Enter your full name.")
    .max(80, "Full name must be 80 characters or fewer."),
  email: z.string().trim().email("Enter an email address in the format you@example.com."),
  password: z
    .string()
    .min(8, "Password must be at least 8 characters long."),
});

export const tutorActionEnum = z.enum([
  "explain_simple",
  "small_example",
  "hint",
  "explain_approach",
  "time_complexity",
  "practice_quiz",
  "full_explanation",
]);

export const tutorRequestSchema = z
  .object({
    contextType: z.enum(["concept", "question"]),
    targetSlug: z
      .string()
      .trim()
      .min(1, "Target concept or question identifier is required.")
      .max(120),
    action: tutorActionEnum,
    hintLevel: z.coerce.number().int().min(1).max(3).optional(),
    userApproach: z
      .string()
      .trim()
      .max(2500, "Your approach description must be 2,500 characters or fewer.")
      .optional(),
    confirmFullExplanation: z.boolean().optional(),
  })
  .superRefine((val, ctx) => {
    if (
      val.action === "explain_approach" &&
      (!val.userApproach || val.userApproach.trim().length < 5)
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ["userApproach"],
        message: "Describe your current approach or idea (at least 5 characters) first.",
      });
    }
    if (
      val.contextType === "question" &&
      val.action === "full_explanation" &&
      val.confirmFullExplanation !== true
    ) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ["confirmFullExplanation"],
        message:
          "Please explicitly confirm you want the full solution explanation instead of a progressive hint.",
      });
    }
  });

export type TutorAction = z.infer<typeof tutorActionEnum>;
export type TutorRequestInput = z.infer<typeof tutorRequestSchema>;
