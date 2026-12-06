open Propositional_compiler

let check name condition =
  if condition then Printf.printf "OK   %s\n" name
  else (
    Printf.printf "FAIL %s\n" name;
    exit 1)

let parses_to str expected = Parser.parse (Lexer.tokenize str) = expected

let () =
  check "TRUE parses to True" (parses_to "true" True);
  check "FALSE parses to False" (parses_to "false" False);
  check "a variable parses to Var" (parses_to "x7" (Var 7));

  check "NOT" (parses_to "~ x0" (Not (Var 0)));

  check "OR"
    (parses_to "(x0 \\/ x1)" (BinOp (Or, Var 0, Var 1)));
  check "AND"
    (parses_to "(x0 /\\ x1)" (BinOp (And, Var 0, Var 1)));
  check "IMPLIES"
    (parses_to "(x0 -> x1)" (BinOp (Implies, Var 0, Var 1)));

  (* the example formula from the original coursework statement *)
  check "nested formula with parentheses on both sides"
    (parses_to "( (x1 \\/ x2) -> (~ x3 \\/ x4) )"
       (BinOp (Implies, BinOp (Or, Var 1, Var 2), BinOp (Or, Not (Var 3), Var 4))));

  (* printer output should re-tokenize and re-parse to the same formula:
     that's what "round-trip" means here, since the printer doesn't need to
     reproduce the exact original spacing *)
  let roundtrip str =
    let original = Parser.parse (Lexer.tokenize str) in
    let printed = Printer.to_string original in
    Parser.parse (Lexer.tokenize printed) = original
  in
  check "printer output re-parses to the same formula"
    (roundtrip "( (x1 \\/ x2) -> (~ x3 \\/ x4) )");

  check "malformed input is rejected, not silently mis-parsed"
    (try
       let _ = Parser.parse (Lexer.tokenize "( x0 \\/ )") in
       false
     with Failure _ -> true);

  print_endline "All tests passed."
