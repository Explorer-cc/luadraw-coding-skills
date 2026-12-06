-- source: luadraw-practice/luadraw-v3.8/doc/src/body-en/luadraw-doc3d-en-section-8-More-Advanced-Examples.tex:294-294 (Luacode)
g:Dfacet( ld.surface(function(u,v) return M(u,v*u^2,v^2*u^4) end, 0,1,0,1), {mode=ld.mShadedOnly, color="cyan"})
