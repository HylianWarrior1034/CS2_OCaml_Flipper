open Recharts

@react.component
let make = (~data: array<Api.pricePoint>) => {
  <ResponsiveContainer
    height={Recharts.Utils.PxOrPrc.encode(Px(320.))}
    width={Recharts.Utils.PxOrPrc.encode(Prc(100.))}>
    <LineChart data margin={"top": 10, "right": 20, "bottom": 0, "left": 10}>
      <CartesianGrid strokeDasharray="3 3" />
      <XAxis dataKey="date" minTickGap=24 tickFormatter={date => date->String.sliceToEnd(~start=5)} />
      <YAxis width=80 domain=["auto", "auto"] tickFormatter=Money.format />
      <Tooltip formatter=Money.format />
      <Line _type=#monotone dataKey="price" name="Price" stroke="#0f766e" strokeWidth=2 dot=false isAnimationActive=false />
    </LineChart>
  </ResponsiveContainer>
}
