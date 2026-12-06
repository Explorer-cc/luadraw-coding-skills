-- source: luadraw-practice/luadraw-v3.8/doc/src/body-en/luadraw-doc-en-Ext-povray.tex:129-130 (Luacode)
        local f = function(x,y) return M(x,y,x^2+y^2) end
        g:Pov_surface(f,-2,2,-2,2, {color=ld.SteelBlue, clip=true})
