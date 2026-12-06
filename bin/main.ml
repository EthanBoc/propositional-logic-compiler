open Propositional_compiler

let demo formula_str =
  Printf.printf "input : %s\n" formula_str;
  let tokens = Lexer.tokenize formula_str in
  let ast = Parser.parse tokens in
  Printf.printf "parsed: %s\n\n" (Printer.to_string ast)

let () =
  demo "( (x1 \\/ x2) -> (~ x3 \\/ x4) )";
  demo "(x0 /\\ x1)";
  demo "~ (x0 -> x1)";
  demo "true";

  print_endline "Rejects malformed input:";
  (try
     let _ = Parser.parse (Lexer.tokenize "( x0 \\/ )") in
     print_endline "  (unexpectedly succeeded)"
   with Failure msg -> Printf.printf "  rejected: %s\n" msg)
