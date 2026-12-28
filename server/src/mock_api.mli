(* Stands in for steamwebapi.com, so the app runs without an API key or network access.
   The JSON has the fields of the real responses that Cs2_watch reads. None means that the
   item does not exist. *)
val item : string -> Yojson.Basic.t option

(* Thirty daily prices, newest first, ending today. *)
val history : string -> Yojson.Basic.t list option
