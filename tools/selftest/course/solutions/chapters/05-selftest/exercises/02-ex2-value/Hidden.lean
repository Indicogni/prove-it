-- @fragment
namespace FirstGap.Hidden
open FirstGap

-- @lesson 05-02
#guard poly answer > 30

-- @lesson 05-02
#guard answer == 0 || poly (answer - 1) ≤ 30

-- @lesson 05-02
example : poly answer = 37 := rfl

end FirstGap.Hidden
