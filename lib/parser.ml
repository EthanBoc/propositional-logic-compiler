open Ast

(* Given the tokens strictly between a formula's outer parentheses, finds
   the binary operator at depth 0 (not inside a nested parenthesised
   sub-formula) and splits the token list around it.

   `depth` tracks how many unmatched LPAR we're currently inside; the
   operator only counts when depth = 0, which is what lets nested
   sub-formulas contain their own OR/AND/IMP without being mistaken for the
   top-level one. Returns (operator, left tokens, right tokens), with the
   trailing closing parenthesis of the enclosing formula dropped from the
   right side. *)
let rec find_top_level_operator (tokens : token list) (depth : int) (left_tokens : token list) :
    binop * token list * token list =
  match (tokens, depth) with
  | OR :: rest, 0 ->
      let _last :: right = List.rev rest in
      (Or, left_tokens, List.rev right)
  | AND :: rest, 0 ->
      let _last :: right = List.rev rest in
      (And, left_tokens, List.rev right)
  | IMP :: rest, 0 ->
      let _last :: right = List.rev rest in
      (Implies, left_tokens, List.rev right)
  | LPAR :: rest, _ -> find_top_level_operator rest (depth + 1) (left_tokens @ [ LPAR ])
  | RPAR :: rest, _ -> find_top_level_operator rest (depth - 1) (left_tokens @ [ RPAR ])
  | t :: rest, _ -> find_top_level_operator rest depth (left_tokens @ [ t ])
  | [], _ -> failwith "no top-level binary operator found: malformed formula"

(* Recursive-descent parse of a token list (no trailing EOF) into a formula. *)
let rec parse_formula (tokens : token list) : formula =
  match tokens with
  | FALSE :: _ -> False
  | TRUE :: _ -> True
  | VAR i :: _ -> Var i
  | LPAR :: rest ->
      let op, left, right = find_top_level_operator rest 0 [] in
      BinOp (op, parse_formula left, parse_formula right)
  | RPAR :: _ -> failwith "unexpected closing parenthesis"
  | NOT :: rest -> Not (parse_formula rest)
  | [] -> failwith "unexpected end of input"

(* Entry point: tokenizes are expected to end with EOF, which this strips
   before parsing. *)
let parse (tokens : token list) : formula =
  match List.rev tokens with
  | EOF :: rest -> parse_formula (List.rev rest)
  | _ -> failwith "token list must end with EOF"
