open Core

type t = { ff1 : float array array; ff_out : float array array } [@@deriving sexp]

let num_inputs = 10
let num_hidden = 128

let get_data (filename : string) : float list list * float list =
  Csv.load filename
  |> List.map ~f:(fun row ->
      let numbers =
        List.filter_map row ~f:(fun cell ->
          match String.strip cell with
          | "" -> None (* data_set.csv has a trailing comma on every line *)
          | cell -> Some (Float.of_string cell))
      in
      (List.take numbers num_inputs, List.nth_exn numbers num_inputs))
  |> List.unzip

(* Prices range from cents to thousands of dollars, so the network is given how far each
   price is from the ten day average rather than the price itself. Most prices stay within
   10% of the average, so the distances are scaled up to be around 1. *)
let normalize (prices : float list) : float array =
  let mean = List.sum (module Float) prices ~f:Fn.id /. Float.of_int (List.length prices) in
  Array.of_list_map prices ~f:(fun price -> if Float.(mean > 0.) then ((price /. mean) -. 1.) *. 10. else 0.)

let dot (a : float array) (b : float array) : float =
  Array.fold2_exn a b ~init:0. ~f:(fun acc x y -> acc +. (x *. y))

let sigmoid (x : float) : float = 1. /. (1. +. Float.exp (-.x))

let forward (model : t) (input : float array) : float array * float =
  let hidden = Array.map model.ff1 ~f:(fun weights -> Float.max 0. (dot weights input)) in
  (hidden, sigmoid (dot model.ff_out.(0) hidden))

let predict_with (model : t) (prices : float list) : float =
  if List.length prices <> num_inputs then
    invalid_argf "expected %d prices, got %d" num_inputs (List.length prices) ();
  snd (forward model (normalize prices))

let load_model (sexp : string) : t = Sexp.of_string sexp |> t_of_sexp

let default_model = lazy (load_model Weights_data.sexp)

let predict (prices : float list) : float = predict_with (Lazy.force default_model) prices

let accuracy (model : t) (inputs : float list list) (labels : float list) : float =
  let correct =
    List.count (List.zip_exn inputs labels) ~f:(fun (prices, label) ->
      Bool.equal Float.(predict_with model prices >= 0.5) Float.(label >= 0.5))
  in
  100. *. Float.of_int correct /. Float.of_int (List.length labels)

(* Stochastic gradient descent on the binary cross-entropy loss, one example at a time. *)
let train ?(epochs = 100) ?(learning_rate = 0.01) ?(seed = 0) (inputs : float list list)
    (labels : float list) : t =
  let random = Random.State.make [| seed |] in
  let weights inputs =
    let bound = 1. /. Float.sqrt (Float.of_int inputs) in
    Array.init inputs ~f:(fun _ -> Random.State.float_range random (-.bound) bound)
  in
  let model =
    { ff1 = Array.init num_hidden ~f:(fun _ -> weights num_inputs);
      ff_out = [| weights num_hidden |] }
  in
  let examples = Array.of_list (List.zip_exn (List.map inputs ~f:normalize) labels) in
  for _ = 1 to epochs do
    Array.permute ~random_state:random examples;
    Array.iter examples ~f:(fun (input, label) ->
      let hidden, output = forward model input in
      let error = output -. label in
      let out = model.ff_out.(0) in
      Array.iteri hidden ~f:(fun i activation ->
        if Float.(activation > 0.) then begin
          let hidden_error = error *. out.(i) in
          out.(i) <- out.(i) -. (learning_rate *. error *. activation);
          let row = model.ff1.(i) in
          Array.iteri input ~f:(fun j x ->
            row.(j) <- row.(j) -. (learning_rate *. hidden_error *. x))
        end))
  done;
  model
