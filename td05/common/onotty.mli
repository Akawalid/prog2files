open Notty.Unescape

class type virtual widget = object
  method virtual draw : unit -> Notty.image
  method _on_keydown : Notty.Unescape.key -> unit
  method _on_mouse_event : mouse -> unit

  method register_key_listener : (key -> unit) -> unit
  (**
    La fonction donnée en argument sera appelée à chaque appui de touche du clavier.
  
    La fonction sera appelée à **chaque** appui de bouton, il n'y a pas de notion de "fenêtre active".
  *)

  method register_mouse_listener : (mouse -> unit) -> unit
  (**
    La fonction donnée en argument sera appelée à chaque clic de la souris.

    La fonction ne sera appelée que si la souris est placée au-dessus du widget.
    *)
end

(** Crée un bouton avec le texte [string] *)
class button : string -> object
  inherit widget
  method set_label : string -> unit
  method draw : unit -> Notty.image
end

class textarea : int -> int -> object
  inherit widget
  method draw : unit -> Notty.image
  method add_line : string -> unit
end

class textfield : int -> object
  inherit widget
  method draw : unit -> Notty.image
  method clear : unit -> unit
  method get_string : unit -> string
end

val outline : Notty.attr -> Notty.image -> Notty.image
(**
  Ajoute une boîte autour de l'image donnée.
  Le style de la boîte est défini pas les attributs donnés : voir [Notty.A] pour les attributs possibles.
*)

val window : widget list -> unit Lwt.t
(** Regroupe les widgets dans un conteneur horizontal, et renvoie un objet affichable par [Lwt_main.run]. *)
