# The simple commands of a shell syntax tree, read from `shfmt --to-json`, one record each:
# {loop, words}. loop is true for a command inside the condition or the body of a for, while or
# until loop, and only there: a command after the loop is outside it. Commands inside a command
# substitution, a subshell, a block, a function body, a here-document's substitutions and every
# branch are found. A here-document body and a comment are data, not commands. A word is its
# literal text with the quotes removed; a variable is written $NAME or ${NAME}; anything else
# that is not literal is empty.

# Quote removal: a backslash outside quotes escapes the next character (\rm is rm); inside double
# quotes it escapes only $ ` " and \. $dq says whether the part is inside double quotes.
def part($dq):
  if .Type == "Lit" then
    (if $dq then (.Value | gsub("\\\\(?<c>[$`\"\\\\])"; .c))
     else (.Value | gsub("\\\\(?<c>.)"; .c)) end)
  elif .Type == "SglQuoted" then .Value
  elif .Type == "DblQuoted" then ([.Parts[]? | part(true)] | join(""))
  elif .Type == "ParamExp" then
    (if .Short then "$" + .Param.Value else "${" + .Param.Value + "}" end)
  elif .Type == "CmdSubst" then "$()"
  else "" end;

def wordstr: [.Parts[]? | part(false)] | join("");

# What a statement gives its command on standard input as text: a here-document or a here-string.
def stdin_text:
  ([.Redirs[]? | select(.Op == "<<" or .Op == "<<-") | .Hdoc | select(. != null) | wordstr]
   + [.Redirs[]? | select(.Op == "<<<") | .Word | wordstr])
  | join("\n");

def walk_commands($l):
  if type == "array" then (.[] | walk_commands($l))
  elif type == "object" then
    if has("Cmd") and .Cmd.Type == "CallExpr" then
      (if (.Cmd.Args | length) > 0
       then {loop: $l, words: [.Cmd.Args[] | wordstr], stdin: stdin_text}
       else empty end),
      ((.Cmd.Args, .Cmd.Assigns, .Redirs) | walk_commands($l))
    elif .Type == "ForClause" then (.Loop | walk_commands($l)), (.Do | walk_commands(true))
    elif .Type == "WhileClause" then ((.Cond, .Do) | walk_commands(true))
    else (.[] | walk_commands($l)) end
  else empty end;

.Stmts | walk_commands(false)
| (if .loop then "1" else "0" end) + "\u001f" + (.words | join("\u001f"))
  + (if .stdin != "" then "\u001e" + .stdin else "" end) + "\u0000"
