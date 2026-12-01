-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CallSites.Hidden

-- The book's rule is the library's, which adds no tax but a handling charge: compared at two
-- prices.
-- @lesson 01-06
#guard CallSites.bookPrice 80 == CallSites.Library.withTax 80

-- @lesson 01-06
#guard CallSites.bookPrice 15 == CallSites.Library.withTax 15

-- The shop item's rule is the shop's, which adds the shop's tax: compared at two prices.
-- @lesson 01-06
#guard CallSites.shopPrice 80 == CallSites.Shop.withTax 80

-- @lesson 01-06
#guard CallSites.shopPrice 15 == CallSites.Shop.withTax 15

-- The wallet's add, at two balances and amounts.
-- @lesson 01-06
#guard CallSites.walletAdd 10 5 == CallSites.Wallet.add 10 5

-- @lesson 01-06
#guard CallSites.walletAdd 0 7 == CallSites.Wallet.add 0 7

-- The section variable `rate` is the first argument of withDiscount: the rate 10 is given, and
-- the function waits for the price. Compared at two prices.
-- @lesson 01-06
#guard CallSites.salePrice 80 == CallSites.withDiscount 10 80

-- @lesson 01-06
#guard CallSites.salePrice 200 == CallSites.withDiscount 10 200

end CallSites.Hidden
