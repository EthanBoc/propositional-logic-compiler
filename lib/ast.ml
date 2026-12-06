(* The language: propositional-logic formulas over variables x0, x1, ...
   Concrete syntax example: ( (x1 \/ x2) -> (~ x3 \/ x4) )
   \/ = or, /\ = and, -> = implies, ~ = not *)

type binop = Or | And | Implies

type formula =
  | False
  | True
  | Var of int
  | Not of formula
  | BinOp of binop * formula * formula

type token = FALSE | TRUE | VAR of int | LPAR | RPAR | NOT | OR | AND | IMP | EOF
