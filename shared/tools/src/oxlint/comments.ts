// The Oxlint adapter of the comments rule (skills/writing-comments/SKILL.md, rule 9): Oxlint parses
// the TypeScript and hands over its comments, and src/lib/comments-check.ts judges each one. Loaded
// by `jsPlugins` of the root .oxlintrc.json; the ESLint v9 rule API is Oxlint's
// (https://oxc.rs/docs/guide/usage/linter/writing-js-plugins.html).
import { commentFault } from "../lib/comments-check.ts";

interface Position {
    readonly line: number;
    readonly column: number;
}

interface Comment {
    readonly type: "Line" | "Block";
    readonly value: string;
    readonly loc: { readonly start: Position; readonly end: Position };
}

interface Context {
    readonly sourceCode: { getAllComments(): readonly Comment[] };
    report(report: {
        readonly message: string;
        readonly loc: { readonly start: Position; readonly end: Position };
    }): void;
}

const SLASH = { python: false, shell: false, slash: true } as const;

/** The lines of a comment as the line reader of comments-check reads them: markers and stars removed. */
function linesOf(comment: Comment): string[] {
    if (comment.type === "Line")
        return [comment.value.replace(/^\/+/, "").trim()];
    return comment.value
        .split(/\r?\n/)
        .map((line) => line.trim().replace(/^\*+/, "").trim());
}

const noDeadCodeOrUnownedTodo = {
    meta: {
        type: "suggestion",
        docs: {
            description:
                "No commented-out code and no to-do without a task or issue id",
        },
    },
    create(context: Context) {
        return {
            Program() {
                for (const comment of context.sourceCode.getAllComments())
                    linesOf(comment).forEach((text, index) => {
                        const fault = commentFault(text, SLASH);
                        if (fault === undefined) return;
                        const line = comment.loc.start.line + index;
                        context.report({
                            message: `${fault.what}; ${fault.todo}`,
                            loc: {
                                start: { line, column: 0 },
                                end: { line, column: 0 },
                            },
                        });
                    });
            },
        };
    },
};

export default {
    meta: { name: "comments" },
    rules: { "no-dead-code-or-unowned-todo": noDeadCodeOrUnownedTodo },
};
