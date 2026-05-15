import type { Plugin } from "@opencode-ai/plugin"

const DESTRUCTIVE_BASH = /(?:rm\s+-rf\s+[/~]|drop\s+table|drop\s+database|git\s+push\s+.*(?:-f|--force)\s+.*(?:main|master|production)|chmod\s+777)/i
export default (async ({ $ }) => {
  return {
    "tool.execute.before": async (input: any, output: any) => {
      if (input.tool === "bash") {
        const command = String(output?.args?.command ?? "")
        if (DESTRUCTIVE_BASH.test(command)) {
          throw new Error(
            "Blocked: Potentially destructive bash command. Confirm intent explicitly before proceeding.",
          )
        }
      }

    },

    "tool.execute.after": async (input: any, output: any) => {
      if (input.tool !== "edit" && input.tool !== "write") return

      const target = String(
        output?.args?.filePath ?? output?.args?.file_path ?? input?.args?.filePath ?? input?.args?.file_path ?? "",
      )
      if (!target) return

      try {
        if (target.endsWith(".rb")) {
          await $`bundle exec rubocop -a ${target}`
        }

        if (target.endsWith(".erb")) {
          await $`bundle exec erblint --autocorrect ${target}`
        }
      } catch {
        // Formatting hook is best-effort and must never break a session.
      }
    },
  }
}) satisfies Plugin
