(* A small neural network (10 inputs, 128 ReLU units, 1 sigmoid output) that estimates the
   chance that an item's price will not fall tomorrow. *)
type t = { ff1 : float array array; ff_out : float array array } [@@deriving sexp]

(* Read a csv of ten prices (newest first) and a 0/1 label per line. *)
val get_data : string -> float list list * float list

(* How far each price is from the average of the list, in units of 10% of the average. *)
val normalize : float list -> float array

val load_model : string -> t

(* Probability, from 0 to 1, given exactly ten daily prices ordered newest first.
   Raises Invalid_argument for any other number of prices. *)
val predict_with : t -> float list -> float

(* [predict_with] using the weights in server/weights.scm. *)
val predict : float list -> float

(* Percentage of rows whose label the model gets right. *)
val accuracy : t -> float list list -> float list -> float

val train : ?epochs:int -> ?learning_rate:float -> ?seed:int -> float list list -> float list -> t
