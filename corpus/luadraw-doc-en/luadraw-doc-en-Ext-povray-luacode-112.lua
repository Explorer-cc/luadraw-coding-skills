-- source: luadraw-practice/luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-povray.tex:112-114 (Luacode)
    local f = function(x,y,z) return x^2+y^2+z^2 - 1 end
    local r = 1.1
    g:Pov_implicit("x*x+y*y+z*z-1", f, {color=ld.SteelBlue, containedby={M(-r,-r,-r), M(r,r,r)}})
