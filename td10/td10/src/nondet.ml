open Monad

module type NONDET = sig
  include MONAD

  val choice : 'a t list -> 'a t
  (** Choix non-déterminisme entre zéro, une ou plusieurs
      possibilités. *)

  val fail : 'a t
  (** Échec. Équivalent à [choice []] : le choix entre zéro
      possibilités. *)

  val either : 'a t -> 'a t -> 'a t
  (** Choix entre deux possibilités. [either a b] est équivalent à
      [choice [a;b]]. *)

  val ( ||| ) : 'a t -> 'a t -> 'a t
  (** Opérateur infixe correspondant à [either]. *)

  val run : 'a t -> 'a list
  (** [run m] exécute le calcul monadique [m] et renvoie la liste des
      valeurs possibles. *)
end

module Nondet : NONDET = struct
  type 'a t = 'a list

  (** Opérations de la monade *)
  let return (x : 'a) : 'a t = [ x ]

  let rec ( >>= ) (m : 'a t) (f : 'a -> 'b t) : 'b t =
    match m with [] -> [] | h :: t -> f h @ (t >>= f)

  (** Non-déterminisme *)

  let choice (al : 'a t list) : 'a t = List.flatten al
  let fail : 'a t = []
  let either (a : 'a t) (b : 'a t) : 'a t = a @ b
  let ( ||| ) = either
  let run (m : 'a t) : 'a list = List.sort_uniq compare m
end
