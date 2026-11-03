/**
 * Deterministic four-direction A* pathfinding for the reconstruction.
 * Coordinates and obstacle sets are supplied by the caller; no historical
 * movement speed or pathfinding policy is implied.
 */
export function findPath({width,height,start,goal,blocked=[]}) {
  for (const [name,p] of [["start",start],["goal",goal]]) {
    if (!Number.isInteger(p?.x) || !Number.isInteger(p?.y)) throw new TypeError(name+" coordinates must be integers");
    if (p.x<0 || p.y<0 || p.x>=width || p.y>=height) return null;
  }
  const key=(p)=>p.x+","+p.y;
  const obstacles=new Set(blocked.map(key));
  if (obstacles.has(key(start)) || obstacles.has(key(goal))) return null;
  const open=[{...start,g:0,f:heuristic(start,goal)}];
  const cameFrom=new Map(), scores=new Map([[key(start),0]]), closed=new Set();
  while(open.length) {
    open.sort((a,b)=>a.f-b.f || a.g-b.g || a.y-b.y || a.x-b.x);
    const current=open.shift(), currentKey=key(current);
    if (current.x===goal.x && current.y===goal.y) {
      const path=[{x:current.x,y:current.y}];
      let cursor=currentKey;
      while(cameFrom.has(cursor)) {
        cursor=cameFrom.get(cursor);
        const [x,y]=cursor.split(",").map(Number);
        path.push({x,y});
      }
      return path.reverse();
    }
    if (closed.has(currentKey)) continue;
    closed.add(currentKey);
    const neighbors=[
      {x:current.x+1,y:current.y},{x:current.x-1,y:current.y},
      {x:current.x,y:current.y+1},{x:current.x,y:current.y-1},
    ].filter(p=>p.x>=0&&p.y>=0&&p.x<width&&p.y<height&&!obstacles.has(key(p)));
    for (const next of neighbors) {
      const nk=key(next), tentative=current.g+1;
      if (tentative >= (scores.get(nk) ?? Infinity)) continue;
      cameFrom.set(nk,currentKey); scores.set(nk,tentative);
      open.push({...next,g:tentative,f:tentative+heuristic(next,goal)});
    }
  }
  return null;
}
function heuristic(a,b){return Math.abs(a.x-b.x)+Math.abs(a.y-b.y);}
