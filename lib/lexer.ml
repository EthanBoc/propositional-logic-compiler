open Ast

(* Each match_* function looks ahead from position i and either recognises
   its token or reports failure, without consuming input on failure — that's
   what lets match_token try every case in turn. *)

let match_variable (s : string) (i : int) (n : int) : int option =
  if i + 1 = n then None
  else
    match s.[i + 1] with
    | '0' .. '9' as c -> Some (Char.code c - Char.code '0')
    | _ -> None

let starts_with (s : string) (i : int) (n : int) (word : string) : bool =
  let len = String.length word in
  i + len <= n && String.sub s i len = word

let match_true s i n = starts_with s i n "true"
let match_false s i n = starts_with s i n "false"
let match_or s i n = starts_with s i n "\\/"
let match_and s i n = starts_with s i n "/\\"
let match_implies s i n = starts_with s i n "->"

(* Tries to recognise one token starting at position i.
   Returns (Some token, next_index) on a match, or (None, i+1) to skip one
   character (whitespace, or anything not part of the grammar). *)
let match_token (s : string) (i : int) (n : int) : token option * int =
  match s.[i] with
  | ' ' -> (None, i + 1)
  | 't' -> if match_true s i n then (Some TRUE, i + 4) else (None, i + 1)
  | 'f' -> if match_false s i n then (Some FALSE, i + 5) else (None, i + 1)
  | 'x' -> (
      match match_variable s i n with
      | None -> (None, i + 1)
      | Some k -> (Some (VAR k), i + 2))
  | '(' -> (Some LPAR, i + 1)
  | ')' -> (Some RPAR, i + 1)
  | '~' -> (Some NOT, i + 1)
  | '\\' -> if match_or s i n then (Some OR, i + 2) else (None, i + 1)
  | '/' -> if match_and s i n then (Some AND, i + 2) else (None, i + 1)
  | '-' -> if match_implies s i n then (Some IMP, i + 2) else (None, i + 1)
  | _ -> (None, i + 1)

(* Turns a formula string into a token list ending with EOF.
   Complexity: O(n) in the length of the string. *)
let tokenize (s : string) : token list =
  let n = String.length s in
  let rec scan i =
    if i = n then [ EOF ]
    else
      match match_token s i n with
      | None, j -> scan j
      | Some tok, j -> tok :: scan j
  in
  scan 0
