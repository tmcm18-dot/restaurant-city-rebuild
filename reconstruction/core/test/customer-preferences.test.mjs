import test from "node:test";
import assert from "node:assert/strict";
import {
  createRestaurant, openRestaurant, admitCustomer, seatCustomer, createOrder,
  evaluateCustomerRecipePreference, admitCustomerGroup,
} from "../src/engine.mjs";

test("customer preferences reject avoided ingredients and score cuisine/tag matches", () => {
  let state=createRestaurant({width:5,height:5,capacity:1});
  const apply=result=>{assert.equal(result.accepted,true,result.reason);state=result.state;};
  apply(openRestaurant(state,"open"));
  apply(admitCustomer(state,"arrival",{preferences:{preferredCuisine:"Italian",preferredTags:["vegetarian"],avoidIngredients:["peanut"]}}));
  const customerId=state.customers[0].id;
  apply(seatCustomer(state,"seat",customerId,"seat-a"));
  const conflict=createOrder(state,"conflict",customerId,{key:"peanut-dish",price:8,
    ingredients:[{key:"peanut",quantity:1}]});
  assert.equal(conflict.reason,"recipe_conflicts_with_customer_preferences");
  assert.equal(state.orders.length,0);
  apply(createOrder(state,"match",customerId,{key:"tomato-pasta",cuisine:"Italian",tags:["vegetarian"],
    price:10,ingredients:[{key:"tomato",quantity:1}]}));
  assert.equal(state.orders[0].preferenceEvaluation.score,15);
  assert.deepEqual(state.orders[0].preferenceEvaluation.matchedTags,["vegetarian"]);
});

test("group preferences are copied to every party member", () => {
  let state=createRestaurant({width:6,height:6,capacity:3});
  const opened=openRestaurant(state,"open");
  assert.equal(opened.accepted,true);
  const admitted=admitCustomerGroup(opened.state,"party",{size:2,preferences:{preferredCuisine:"Mexican"}});
  assert.equal(admitted.accepted,true,admitted.reason);
  assert.ok(admitted.state.customers.every(customer=>customer.preferences.preferredCuisine==="Mexican"));
  assert.deepEqual(evaluateCustomerRecipePreference(admitted.state.customers[0],{
    cuisine:"Mexican",ingredients:[{key:"corn",quantity:1}],tags:[]
  }).score,10);
});
