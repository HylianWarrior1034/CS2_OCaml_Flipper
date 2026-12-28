val error : Dream.status -> string -> Dream.response Lwt.t

(* Whether the server is using mock data. *)
val status : unit -> Dream.response Lwt.t

val item_data : string -> string -> Dream.response Lwt.t

(* Up to thirty prices, newest first. *)
val item_history : string -> string -> string -> Dream.response Lwt.t

(* Chance, from 0 to 1, of the price not falling tomorrow. Needs ten prices, newest first. *)
val item_prediction : float list -> Dream.response Lwt.t
