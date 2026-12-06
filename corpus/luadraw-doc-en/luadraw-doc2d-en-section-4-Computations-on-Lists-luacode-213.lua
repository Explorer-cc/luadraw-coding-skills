-- source: luadraw-practice/luadraw-v3.8/doc/src/body-en/luadraw-doc2d-en-section-4-Computations-on-Lists.tex:213-217 (Luacode)
local Z = cpx.Z
local f = function(a,b)
    return 2*Z(a,1/b)
end
print(f(1,0))
