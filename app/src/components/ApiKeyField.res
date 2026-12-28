@react.component
let make = (~apiKey: string, ~setApiKey, ~error: bool) =>
  <Mui.TextField
    error
    id="api-key"
    fullWidth=true
    label={React.string("Steam Web API key")}
    value={Mui.TextField.Value.string(apiKey)}
    onChange={event => {
      let value = ReactEvent.Form.target(event)["value"]
      setApiKey(_ => value->String.trim)
    }}
  />
