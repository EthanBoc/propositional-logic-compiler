# Propositional Logic Compiler

A lexer and recursive-descent parser for propositional logic formulas, turning a string like `( (x1 \/ x2) -> (~ x3 \/ x4) )` into an abstract syntax tree. Written during my CPGE MPI coursework (Lycée Montaigne, 2024–2025), restructured into a Dune project with tests for this portfolio.

## The language

```
formula ::= "true" | "false" | "x" digit
          | "~" formula
          | "(" formula binop formula ")"
binop   ::= "\/" | "/\" | "->"
```

`\/` is OR, `/\` is AND, `->` is IMPLIES, `~` is NOT. Variables are `x` followed by a single digit.

## Pipeline

```
"( x0 /\ x1 )"  --[Lexer.tokenize]-->  [LPAR; VAR 0; AND; VAR 1; RPAR; EOF]  --[Parser.parse]-->  BinOp (And, Var 0, Var 1)
```

- **`lexer.ml`** — character-by-character scan, O(n) in the input length. Each `match_*` function looks ahead without consuming input on failure, so `match_token` can try every case in turn.
- **`parser.ml`** — recursive descent. The interesting part is `find_top_level_operator`: inside a parenthesised group, it walks the tokens tracking paren depth, and only treats an operator as "the" binary operator once depth returns to 0 — which is what lets a formula like `(~ x3 \/ x4)` correctly split on the outer `\/` without being confused by nothing being nested here, or a formula like `((x1 \/ x2) -> (x3 /\ x4))` split on the outer `->` without being thrown off by the `\/` and `/\` nested one level deeper.
- **`printer.ml`** — the one piece not in the original coursework: a pretty-printer for round-tripping a parsed formula back to a string, added so the demo and tests have something readable to check against.

## Run it

```bash
dune exec bin/main.exe   # parses and re-prints a few example formulas, then shows a rejected malformed input
dune test                # 10 checks: token-level cases, the worked example from the assignment, a print/re-parse round trip, and one malformed-input case
```

## Known limitation

Parentheses may only wrap a binary sub-formula (`(formula binop formula)`) — `find_top_level_operator` assumes there is a binary operator to find. Wrapping a bare variable or negation in redundant parentheses, like `(~ x1)` or `(x0)`, isn't accepted, even though it reads as valid propositional logic. Removing this restriction would mean parsing a general formula instead of always splitting on a binary operator, which is a different (if not so different) function to write in this parser. The workaround is to just not use the redundant parentheses, which the language doesn't require anyway: `~ x1` and `x0` both work fine.
