let bad_request (message : string) : Dream.response Lwt.t = Cs2_service.error `Bad_Request message

(* The API key is only needed for live data, so it may be missing. *)
let api_key (request : Dream.request) : string =
  Option.value (Dream.query request "api_key") ~default:""

let status : Dream.route = Dream.get "/status" (fun _ -> Cs2_service.status ())

(* Get item hashname and retreive general information about the item.*)
let item_data : Dream.route =
  Dream.get "/item/data" (fun request ->
    match Dream.query request "item_hash" with
    | Some item_hash -> Cs2_service.item_data (api_key request) (String.trim item_hash)
    | None -> bad_request "item_hash is required")

(* Get item hashname and retreive its most recent prices.*)
let item_history : Dream.route =
  Dream.get "/item/history" (fun request ->
    let interval = Option.value (Dream.query request "interval") ~default:"1" in
    match Dream.query request "item_hash" with
    | Some item_hash -> Cs2_service.item_history (api_key request) (String.trim item_hash) interval
    | None -> bad_request "item_hash is required")

(* Get the last ten prices, data1 (newest) to data10, and call proper function from Cs2_service to make prediction.*)
let item_prediction : Dream.route =
  Dream.get "/item/prediction" (fun request ->
    let prices =
      List.init 10 (fun i -> Printf.sprintf "data%d" (i + 1))
      |> List.filter_map (fun name -> Option.bind (Dream.query request name) float_of_string_opt)
      |> List.filter (fun price -> Float.is_finite price && price >= 0.)
    in
    if List.length prices = 10 then Cs2_service.item_prediction prices
    else bad_request "data1 to data10 must all be prices")
