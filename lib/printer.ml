open Ast

let string_of_binop = function Or -> "\\/" | And -> "/\\" | Implies -> "->"

let rec to_string (f : formula) : string =
  match f with
  | False -> "false"
  | True -> "true"
  | Var i -> Printf.sprintf "x%d" i
  | Not f -> Printf.sprintf "~ %s" (to_string f)
  | BinOp (op, l, r) -> Printf.sprintf "(%s %s %s)" (to_string l) (string_of_binop op) (to_string r)
