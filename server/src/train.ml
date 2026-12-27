(* Retrains the price model:
   dune exec server/src/train.exe -- even_dataset.csv server/weights.scm *)
open Core

let () =
  match Sys.get_argv () with
  | [| _; data_file; weights_file |] ->
    (* Repeated rows would put the same example in both halves of a held-out split. *)
    let inputs, labels =
      let inputs, labels = Prediction.get_data data_file in
      List.zip_exn inputs labels
      |> List.dedup_and_sort ~compare:[%compare: float list * float]
      |> List.permute ~random_state:(Random.State.make [| 0 |])
      |> List.unzip
    in
    let folds = 5 in
    let split fold keep =
      List.zip_exn inputs labels
      |> List.filteri ~f:(fun i _ -> Bool.equal keep (i % folds <> fold))
      |> List.unzip
    in
    let scores =
      List.init folds ~f:(fun fold ->
        let train_inputs, train_labels = split fold true in
        let test_inputs, test_labels = split fold false in
        Prediction.accuracy (Prediction.train train_inputs train_labels) test_inputs test_labels)
    in
    printf "Held-out accuracy (%d-fold): %.1f%%\n" folds
      (List.sum (module Float) scores ~f:Fn.id /. Float.of_int folds);
    let model = Prediction.train inputs labels in
    printf "Training accuracy: %.1f%%\n" (Prediction.accuracy model inputs labels);
    Out_channel.write_all weights_file
      ~data:(Sexp.to_string_hum (Prediction.sexp_of_t model) ^ "\n")
  | _ ->
    eprintf "usage: train.exe DATA_CSV WEIGHTS_FILE\n";
    exit 1
