let refreshMs = 60_000

@react.component
let make = (~item: Watch.t, ~apiKey: string, ~onDelete) => {
  let (price, setPrice) = React.useState((_): option<result<float, string>> => None)

  React.useEffect2(() => {
    let active = ref(true)
    let load = async () => {
      let response = await Api.getItem(~apiKey, ~itemHash=item.itemHash)
      if active.contents {
        setPrice(_ => Some(response->Result.map((item: Api.item) => item.price)))
      }
    }
    load()->ignore
    let timer = setInterval(() => load()->ignore, refreshMs)
    Some(
      () => {
        active := false
        clearInterval(timer)
      },
    )
  }, (item.itemHash, apiKey))

  let alert = switch price {
  | Some(Ok(price)) => Watch.isAlert(item, price)
  | _ => false
  }

  <li
    className={`flex items-center justify-between gap-4 bg-white shadow-md rounded-xl p-5 border-l-8 ${alert
        ? "border-red-600"
        : "border-transparent"}`}>
    <div className="min-w-0">
      <p className="font-semibold break-words"> {React.string(item.itemHash)} </p>
      <p className="text-sm text-gray-600">
        {React.string(
          `Alert when ${Watch.thresholdLabel(item.threshold)} ${Money.format(item.target)}`,
        )}
      </p>
      {switch price {
      | None => <p className="text-sm"> {React.string("Loading price...")} </p>
      | Some(Error(message)) =>
        <p className="text-sm text-red-700"> {React.string(message)} </p>
      | Some(Ok(price)) => <p> {React.string(`Now ${Money.format(price)}`)} </p>
      }}
    </div>
    <div className="flex items-center gap-4">
      {alert
        ? <span role="alert" className="font-bold text-red-700"> {React.string("ALERT")} </span>
        : React.null}
      <button
        className="font-bold uppercase text-xs py-3 px-6 rounded-lg bg-gray-900 text-white"
        ariaLabel={`Delete ${item.itemHash}`}
        onClick={_ => onDelete()}>
        {React.string("Delete")}
      </button>
    </div>
  </li>
}
