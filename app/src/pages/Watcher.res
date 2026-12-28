let priceRegex = %re("/^\d*(\.\d{0,2})?$/")

@react.component
let make = (~mock: bool, ~apiKey: string, ~setApiKey, ~items: array<Watch.t>, ~setItems) => {
  let (itemHash, setItemHash) = React.useState(_ => "")
  let (threshold, setThreshold) = React.useState(_ => Watch.AtLeast)
  let (target, setTarget) = React.useState(_ => "")
  let (submitted, setSubmitted) = React.useState(_ => false)

  let missingItem = itemHash->String.trim == ""
  let parsedTarget = target->Float.fromString

  let addItem = () =>
    switch parsedTarget {
    | Some(target) if !missingItem =>
      setItems((items: array<Watch.t>) =>
        [
          {Watch.id: Watch.nextId(items), itemHash: itemHash->String.trim, threshold, target},
        ]->Array.concat(items)
      )
      setItemHash(_ => "")
      setTarget(_ => "")
      setSubmitted(_ => false)
    | _ => setSubmitted(_ => true)
    }

  <div className="flex flex-col items-center gap-6 p-5">
    <form
      className="flex flex-col sm:flex-row sm:items-end gap-6 bg-white shadow-md rounded-xl p-5 w-full max-w-3xl"
      onSubmit={event => {
        ReactEvent.Form.preventDefault(event)
        addItem()
      }}>
      <Mui.TextField
        error={submitted && missingItem}
        id="item-name"
        fullWidth=true
        label={React.string("Item name")}
        value={Mui.TextField.Value.string(itemHash)}
        onChange={event => {
          let value = ReactEvent.Form.target(event)["value"]
          setItemHash(_ => value)
        }}
      />
      <label className="text-sm text-gray-600 flex flex-col gap-1 whitespace-nowrap">
        {React.string("Alert when price is")}
        <select
          className="text-base text-black border-b border-gray-500 bg-white py-1"
          value={switch threshold {
          | AtLeast => ">="
          | Below => "<"
          }}
          onChange={event => {
            let value = ReactEvent.Form.target(event)["value"]
            setThreshold(_ => value == "<" ? Below : AtLeast)
          }}>
          <option value=">="> {React.string("at or above")} </option>
          <option value="<"> {React.string("below")} </option>
        </select>
      </label>
      <Mui.TextField
        error={submitted && parsedTarget->Option.isNone}
        id="target-price"
        label={React.string("Price in USD")}
        value={Mui.TextField.Value.string(target)}
        onChange={event => {
          let value = ReactEvent.Form.target(event)["value"]
          if priceRegex->RegExp.test(value) {
            setTarget(_ => value)
          }
        }}
      />
      <button
        type_="submit"
        className="font-bold uppercase text-xs py-3 px-6 rounded-lg bg-gray-900 text-white">
        {React.string("Add")}
      </button>
    </form>
    {mock
      ? React.null
      : <div className="bg-white shadow-md rounded-xl p-5 w-full max-w-3xl">
          <ApiKeyField apiKey setApiKey error={apiKey == ""} />
        </div>}
    {items->Array.length == 0
      ? <p className="text-gray-600"> {React.string("Add an item to watch its price.")} </p>
      : <ul className="flex flex-col gap-4 w-full max-w-3xl">
          {items
          ->Array.map(item =>
            <WatcherItem
              key={Int.toString(item.id)}
              item
              apiKey
              onDelete={() =>
                setItems((items: array<Watch.t>) => items->Array.filter(other => other.id != item.id))}
            />
          )
          ->React.array}
        </ul>}
  </div>
}
