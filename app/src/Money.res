let format = (price: float) => "$" ++ Float.toFixedWithPrecision(price, ~digits=2)
