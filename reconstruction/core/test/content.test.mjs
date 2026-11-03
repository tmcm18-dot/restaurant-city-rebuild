import test from "node:test";
import assert from "node:assert/strict";
import {readFileSync} from "node:fs";
import {fileURLToPath} from "node:url";
import {dirname,resolve} from "node:path";

const here=dirname(fileURLToPath(import.meta.url));
const profile=JSON.parse(readFileSync(resolve(here,"../../content/profiles/development-v1.json"),"utf8"));
test("development content is explicitly provisional and internally consistent",()=>{
  assert.equal(profile.evidenceStatus,"provisional");
  assert.equal(profile.restaurant.evidenceStatus,"provisional");
  assert.equal(profile.restaurant.profileKey,profile.profileKey);
  assert.ok(profile.recipes.length>0);
  for(const recipe of profile.recipes){
    assert.ok(recipe.key);
    assert.ok(Number.isFinite(recipe.price)&&recipe.price>0);
    assert.ok(Number.isSafeInteger(recipe.prepTicks)&&recipe.prepTicks>=0);
    assert.ok(recipe.ingredients.length>0);
  }
});
