import test from "node:test";
import assert from "node:assert/strict";
import {findPath} from "../src/navigation.mjs";
import {tileToScreen,screenToTile,sortByIsometricDepth} from "../src/isometric.mjs";

test("finds shortest deterministic orthogonal route",()=>{
  const path=findPath({width:5,height:5,start:{x:0,y:0},goal:{x:2,y:2}});
  assert.equal(path.length,5);
  assert.deepEqual(path[0],{x:0,y:0});
  assert.deepEqual(path.at(-1),{x:2,y:2});
});
test("routes around occupied cells without crossing them",()=>{
  const blocked=[{x:1,y:0},{x:1,y:1},{x:1,y:2}];
  const path=findPath({width:4,height:4,start:{x:0,y:1},goal:{x:3,y:1},blocked});
  assert.ok(path);
  assert.equal(path.some(p=>blocked.some(b=>b.x===p.x&&b.y===p.y)),false);
});
test("returns null when target is blocked or unreachable",()=>{
  assert.equal(findPath({width:3,height:3,start:{x:0,y:0},goal:{x:1,y:1},blocked:[{x:1,y:1}]}),null);
  assert.equal(findPath({width:3,height:3,start:{x:0,y:0},goal:{x:2,y:2},blocked:[
    {x:1,y:0},{x:0,y:1},{x:1,y:1},{x:2,y:1},{x:1,y:2}
  ]}),null);
});
test("isometric coordinate conversion round-trips tile positions",()=>{
  const dims={tileWidth:64,tileHeight:32}, origin={x:320,y:40};
  const screen=tileToScreen({x:4,y:2},dims,origin);
  const tile=screenToTile(screen,dims,origin);
  assert.ok(Math.abs(tile.x-4)<1e-9);
  assert.ok(Math.abs(tile.y-2)<1e-9);
});
test("depth sorting is stable and ordered by diagonal depth",()=>{
  const items=[{id:"back",x:2,y:2},{id:"front",x:0,y:0},{id:"mid",x:1,y:1}];
  assert.deepEqual(sortByIsometricDepth(items).map(x=>x.id),["front","mid","back"]);
});
