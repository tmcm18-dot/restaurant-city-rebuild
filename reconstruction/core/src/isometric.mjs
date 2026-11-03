/**
 * Isometric coordinate helpers. Dimensions are presentation parameters,
 * not claims about the original game's pixel grid.
 */
export function tileToScreen({x,y},{tileWidth,tileHeight},origin={x:0,y:0}) {
  validateDimensions(tileWidth,tileHeight);
  return {
    x:origin.x+(x-y)*(tileWidth/2),
    y:origin.y+(x+y)*(tileHeight/2),
  };
}
export function screenToTile({x,y},{tileWidth,tileHeight},origin={x:0,y:0}) {
  validateDimensions(tileWidth,tileHeight);
  const sx=(x-origin.x)/(tileWidth/2), sy=(y-origin.y)/(tileHeight/2);
  return {x:(sx+sy)/2,y:(sy-sx)/2};
}
export function sortByIsometricDepth(items) {
  return [...items].sort((a,b)=>(a.y+a.x)-(b.y+b.x) || a.x-b.x || a.y-b.y);
}
function validateDimensions(w,h) {
  if (!Number.isFinite(w)||!Number.isFinite(h)||w<=0||h<=0) throw new TypeError("tile dimensions must be positive finite numbers");
}
