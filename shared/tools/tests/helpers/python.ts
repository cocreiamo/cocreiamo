// What a test of Python scripts asks of the interpreter that still runs them: the modules a script
// imports (read by the language's own syntax tree, never by a pattern) and the names of its standard
// library. Both answers are JSON.
import { FileError, parseJsonText } from "../../../core/src/index.ts";
import { runTool } from "./run-tool.ts";

const IMPORTS = `
import ast, json, sys
tree = ast.parse(sys.stdin.read())
names = set()
for node in ast.walk(tree):
    if isinstance(node, ast.Import):
        names |= {a.name.split(".")[0] for a in node.names}
    elif isinstance(node, ast.ImportFrom) and node.level == 0 and node.module:
        names.add(node.module.split(".")[0])
print(json.dumps(sorted(names)))
`;

const STDLIB = `
import json, sys
print(json.dumps(sorted(sys.stdlib_module_names)))
`;

function strings(file: string, text: string): string[] {
    const parsed = parseJsonText(file, text);
    if (
        !Array.isArray(parsed) ||
        parsed.some((item) => typeof item !== "string")
    )
        throw new FileError(file, "", "is not a list of strings");
    return parsed as string[];
}

/** The top-level modules a Python source imports (relative imports are not modules). */
export function pythonImports(source: string, cwd: string): string[] {
    const result = runTool("python3", ["-I", "-c", IMPORTS], cwd, source);
    if (result.status !== 0)
        throw new Error(`python3 could not read the source: ${result.stderr}`);
    return strings("python3 imports", result.stdout);
}

export function pythonStdlib(cwd: string): ReadonlySet<string> {
    const result = runTool("python3", ["-I", "-c", STDLIB], cwd);
    if (result.status !== 0)
        throw new Error(`python3 failed: ${result.stderr}`);
    return new Set(strings("python3 stdlib", result.stdout));
}
