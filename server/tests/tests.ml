open Core
open OUnit2
open Cs2_watch
open Prediction

let example_items_string = "[{\"id\":\"44e89137-6d16-4095-bc86-3e76cde3ab3f\",\"markethashname\":\"\\u2605 Hand Wraps | Constrictor (Battle-Scarred)\",\"marketname\":\"\\u2605 Hand Wraps | Constrictor (Battle-Scarred)\",\"slug\":\"hand-wraps-constrictor-battle-scarred\",\"color\":\"eb4b4b\",\"bordercolor\":\"8650ac\",\"pricelatest\":67.76,\"pricelatestsell\":65,\"priceupdatedat\":\"2023-12-04 00:44:14\",\"pricereal\":45.5,\"pricerealcreatedat\":\"2023-12-04 01:45:00\",\"winlosspercentage\":\"32.85\",\"pricemedian\":69.4,\"priceavg\":68.94,\"pricemin\":51.38,\"pricemax\":80.37,\"pricesafe\":65.05,\"pricesafe24h\":62.12,\"pricesafe7d\":62.12,\"pricesafe30d\":67.08,\"pricesafe90d\":69.26,\"unstable\":1,\"unstablereason\":\"LOW_SALES_WEEK\",\"offervolume\":23,\"sold24h\":5,\"sold7d\":41,\"sold30d\":211,\"sold90d\":867,\"wear\":\"bs\",\"itemgroup\":\"gloves\",\"itemtype\":\"hand wraps\",\"itemname\":\"constrictor\",\"rarity\":\"extraordinary\",\"quality\":\"unusual\",\"isstattrack\":0,\"isstar\":1,\"markettradablerestriction\":7,\"updatedat\":\"2023-12-04 01:45:53\",\"itemimage\":\"https:\\/\\/steamcommunity-a.akamaihd.net\\/economy\\/image\\/-9a81dlWLwJ2UUGcVs_nsVtzdOEdtWwKGZZLQHTxDZ7I56KU0Zwwo4NUX4oFJZEHLbXH5ApeO4YmlhxYQknCRvCo04DfVlxgLQFFibKkJQN3wfLYYgJK7dKyg5KKh8j4NrrFnm5D8fpihOjK8J_-gVqLpAE9PT6mS97AI0B3DgSBuAbr37_r0Z7tvZqdz3FmuSMms37Znhe01REfPbdqhvbNG1qeA6EbSKWDVHPO8Mcknz4_Kg0\"}]"
let example_history_string = "[{\"id\":106913563,\"avg\":avg,\"median\":0.49,\"price\":0.49,\"sold\":1,\"ismonthly\":false,\"createdat\":\"2023-12-04T00:00:00+00:00\",\"itemid\":\"4bb07540-6e27-434c-8e31-ebb13b408fcb\"},{\"id\":106913562,\"avg\":0.52,\"median\":0.52,\"price\":0.5,\"sold\":4,\"ismonthly\":false,\"createdat\":\"2023-12-03T00:00:00+00:00\",\"itemid\":\"4bb07540-6e27-434c-8e31-ebb13b408fcb\"},]"
let example_date_string = "2023-12-04T00:00:00+00:00"
let example_date = {year = 2023; month = 12; day = 4; hour = 0; minute = 0; second = 0}

let example_history =
  [
    {
      id = 106913563;
      price = 0.49;
      num_sold = 1;
      itemId = "4bb07540-6e27-434c-8e31-ebb13b408fcb";
      time =
      {
        year = 2023;
        month = 12;
        day = 4;
        hour = 0;
        minute = 0;
        second = 0;
      };
    };
  ]

let example_item_list =
  [
    {
      itemName = "\\u2605 Hand Wraps | Constrictor (Battle-Scarred)";
      itemGroup = "gloves";
      itemType = "hand wraps";
      itemId = "44e89137-6d16-4095-bc86-3e76cde3ab3f";
      lowestSellPrice = 51.38;
    }
  ]

let example_item =
  {
    itemName = "\\u2605 Hand Wraps | Constrictor (Battle-Scarred)";
    itemGroup = "gloves";
    itemType = "hand wraps";
    itemId = "44e89137-6d16-4095-bc86-3e76cde3ab3f";
    lowestSellPrice = 51.38;
  }

let example_cs2_item_list =
  [
    {
      collection = "Control Collection";
      weapon = "MP5-SD";
      skin = "Nitro";
      quality = "Industrial Grade";
      url = "https://steamcommunity.com/market/search?appid=730&q=MP5-SD%20Nitro";
    }
  ]

let test_parse_items _ =
  let items_objects = parse_items example_items_string in
  assert_equal  items_objects
  [
    "{\"id\":\"44e89137-6d16-4095-bc86-3e76cde3ab3f\",\"markethashname\":\"\\u2605 Hand Wraps | Constrictor (Battle-Scarred)\",\"marketname\":\"\\u2605 Hand Wraps | Constrictor (Battle-Scarred)\",\"slug\":\"hand-wraps-constrictor-battle-scarred\",\"color\":\"eb4b4b\",\"bordercolor\":\"8650ac\",\"pricelatest\":67.76,\"pricelatestsell\":65,\"priceupdatedat\":\"2023-12-04 00:44:14\",\"pricereal\":45.5,\"pricerealcreatedat\":\"2023-12-04 01:45:00\",\"winlosspercentage\":\"32.85\",\"pricemedian\":69.4,\"priceavg\":68.94,\"pricemin\":51.38,\"pricemax\":80.37,\"pricesafe\":65.05,\"pricesafe24h\":62.12,\"pricesafe7d\":62.12,\"pricesafe30d\":67.08,\"pricesafe90d\":69.26,\"unstable\":1,\"unstablereason\":\"LOW_SALES_WEEK\",\"offervolume\":23,\"sold24h\":5,\"sold7d\":41,\"sold30d\":211,\"sold90d\":867,\"wear\":\"bs\",\"itemgroup\":\"gloves\",\"itemtype\":\"hand wraps\",\"itemname\":\"constrictor\",\"rarity\":\"extraordinary\",\"quality\":\"unusual\",\"isstattrack\":0,\"isstar\":1,\"markettradablerestriction\":7,\"updatedat\":\"2023-12-04 01:45:53\",\"itemimage\":\"https:\\/\\/steamcommunity-a.akamaihd.net\\/economy\\/image\\/-9a81dlWLwJ2UUGcVs_nsVtzdOEdtWwKGZZLQHTxDZ7I56KU0Zwwo4NUX4oFJZEHLbXH5ApeO4YmlhxYQknCRvCo04DfVlxgLQFFibKkJQN3wfLYYgJK7dKyg5KKh8j4NrrFnm5D8fpihOjK8J_-gVqLpAE9PT6mS97AI0B3DgSBuAbr37_r0Z7tvZqdz3FmuSMms37Znhe01REfPbdqhvbNG1qeA6EbSKWDVHPO8Mcknz4_Kg0\"}"
  ]

let test_parse_history _ =
  let history_objects = parse_history example_history_string in
  assert_equal  history_objects
  [
    "{\"id\":106913563,\"avg\":avg,\"median\":0.49,\"price\":0.49,\"sold\":1,\"ismonthly\":false,\"createdat\":\"2023-12-04T00:00:00+00:00\",\"itemid\":\"4bb07540-6e27-434c-8e31-ebb13b408fcb\"}";
    "{\"id\":106913562,\"avg\":0.52,\"median\":0.52,\"price\":0.5,\"sold\":4,\"ismonthly\":false,\"createdat\":\"2023-12-03T00:00:00+00:00\",\"itemid\":\"4bb07540-6e27-434c-8e31-ebb13b408fcb\"}"
  ]

let test_date_of_string _ =
  assert_equal (date_of_string example_date_string) example_date

let test_yojson_to_steam_item _ =
  assert_equal (yojson_to_steam_item (Yojson.Basic.from_file ("example_item.json"))) example_item

let test_yojson_to_steam_items _ =
  assert_equal (yojson_to_steam_items [(Yojson.Basic.from_file ("example_item.json"))]) example_item_list

let test_yojson_to_history _ =
  assert_equal (yojson_to_history [(Yojson.Basic.from_file ("example_price_point.json"))]) example_history

let test_yojson_to_cs2_items _ =
  assert_equal (yojson_to_cs2_items [(Yojson.Basic.from_file ("example_cs2_item.json"))]) example_cs2_item_list

let cs2_watch_tests = "CS2 Watcher Tests" >: test_list [
  "parse_items" >:: test_parse_items;
  "parse_history" >:: test_parse_history;
  "date_of_string" >:: test_date_of_string;
  "yojson_to_item" >:: test_yojson_to_steam_item;
  "yojson_to_items" >:: test_yojson_to_steam_items;
  "yojson_to_history" >:: test_yojson_to_history;
  "yojson_to_cs2_items" >:: test_yojson_to_cs2_items;
]

let mock_items = [ "AK-47 | Redline (Field-Tested)"; "MP9 | Hypnotic (Minimal Wear)" ]

let test_mock_history _ =
  List.iter mock_items ~f:(fun name ->
    let history = Mock_api.history name |> Option.value_exn |> yojson_to_history in
    assert_equal 30 (List.length history);
    assert_bool "prices are positive" (List.for_all history ~f:(fun p -> Float.(p.price > 0.)));
    let days = List.map history ~f:(fun p -> (p.time.year, p.time.month, p.time.day)) in
    assert_bool "newest first, one price per day"
      (List.is_sorted_strictly days ~compare:(fun a b -> [%compare: int * int * int] b a)))

let test_mock_item _ =
  List.iter mock_items ~f:(fun name ->
    let item = Mock_api.item name |> Option.value_exn |> yojson_to_steam_item in
    let latest = Mock_api.history name |> Option.value_exn |> yojson_to_history |> List.hd_exn in
    assert_equal name item.itemName;
    assert_equal latest.price item.lowestSellPrice)

let test_mock_unknown_item _ =
  assert_equal None (Mock_api.item "not an item");
  assert_equal None (Mock_api.history "")

let mock_api_tests = "Mock API Tests" >: test_list [
  "history" >:: test_mock_history;
  "item" >:: test_mock_item;
  "unknown_item" >:: test_mock_unknown_item;
]

let test_predict _ =
  let rising = List.init 10 ~f:(fun i -> 20. -. Float.of_int i) in
  let falling = List.rev rising in
  let probability = predict rising in
  assert_bool "is a probability" Float.(probability >= 0. && probability <= 1.);
  assert_bool "depends on the prices" Float.(abs (probability -. predict falling) > 0.01);
  assert_bool "does not depend on how expensive the item is"
    Float.(abs (probability -. predict (List.map rising ~f:(fun p -> p *. 100.))) < 1e-6)

let test_predict_wrong_length _ =
  assert_raises (Invalid_argument "expected 10 prices, got 1") (fun () -> predict [ 1. ])

let test_train _ =
  let spike = 20. :: List.init 9 ~f:(fun _ -> 10.) in
  let dip = 5. :: List.init 9 ~f:(fun _ -> 10.) in
  let inputs = [ spike; dip ] and labels = [ 0.; 1. ] in
  assert_equal 100. (accuracy (train inputs labels) inputs labels)

let test_get_data _ = 
  assert_equal ([[0.530000;0.520000;0.550000;0.540000;0.530000;0.540000;0.530000;0.480000;0.560000;0.560000]; 
  [0.430000;0.450000;0.540000;0.420000;0.480000;0.530000;0.480000;0.430000;0.470000;0.480000]], 
  [1.0; 1.0]) @@ get_data "../../test.csv"

let ml_model_tests = "ML Model Function Tests" >: test_list [
  "predict" >:: test_predict;
  "predict_wrong_length" >:: test_predict_wrong_length;
  "train" >:: test_train;
  "get_data" >:: test_get_data;
]

let series = "CS2 Flipper Tests" >::: [
  cs2_watch_tests;
  mock_api_tests;
  ml_model_tests;
]

let () =
  run_test_tt_main series