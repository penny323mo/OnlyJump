const test=require('node:test');
const assert=require('node:assert/strict');
const five=require('../web/five.js');

const site='https://example.org/OnlyJump/?temporary=1&lite=1&v=old#five=1-33333-999';
const run={marks:[20,60,0,100,100],cs:1037};
test('coach starts with a skipped stop or the most distant first contact',()=>{
  assert.equal(five.focusStop([[21,0],null,[40,50],null,[0,0]]),1);
  assert.equal(five.focusStop([[20,0],[0,-60],[40,50],[0,0],[42,42]]),2);
  assert.equal(five.focusStop([[0,0],[0,0],[0,0],[0,0],[0,0]]),0);
});
test('course-relative coaching corrects the larger error and respects actual gold scores',()=>{
  assert.match(five.advice([20,-90],20),/遲/);
  assert.match(five.advice([20,90],20),/早/);
  assert.match(five.advice([40,-4],60),/向左/);
  assert.match(five.advice([-40,4],60),/向右/);
  assert.match(five.advice([0,-28],100),/金心/);
  assert.match(five.advice(null,0),/未落/);
});
test('share only the completed player ticket, without settings or the invitation',()=>{
  assert.equal(five.link(site,run),'https://example.org/OnlyJump/#five=1-12033-1037');
  assert.equal(five.link(site,{marks:[100,100],cs:100}),null);
  assert.equal(five.link(site,{marks:[100,60,20,0,40],cs:100}),null);
  assert.equal(five.link(site,{marks:['20',20,20,20,20],cs:100}),null);
  for(const cs of [0,-1,10.1,NaN,Infinity,1e9+1,'2'])assert.equal(five.link(site,{...run,cs}),null);
});
test('all five-slot cards round trip with ties and skipped stations intact',()=>{
  for(let n=0;n<1024;n++){
    const ticket={marks:Array.from({length:5},(_,i)=>[0,20,60,100][n>>(i*2)&3]),cs:n+1};
    assert.deepEqual(five.read(new URL(five.link(site,ticket)).hash),ticket);
  }
  assert.equal(five.clock(5999),'00:59.99');
  assert.equal(five.clock(6000),'01:00.00');
});
test('reject unsupported, malformed and oversized fragments',()=>{
  for(const hash of ['','#five=','five=1-12333-90','#five=2-12333-90','#five=1-00004-90',
      '#five=1-1233-90','#five=1-123330-90','#five=1-12333-00','#five=1-12333-090',
      '#five=1-00000-0','#five=1-00001-1000000001','#five=1-12333-5.9',
      '#five=1-12333-5&temporary=1','#five=1-12333-10%00','#five=1-12333-5\n',
      '#five=1-12333-'+ '1'.repeat(30000)])assert.equal(five.read(hash),null);
});
test('compare the same number of landings, then use time only at equal final scores',()=>{
  assert.equal(five.margin([100],run),80);
  assert.equal(five.margin([20,60],run),0);
  assert.equal(five.margin([20,0,0],run),-60);
  assert.equal(five.margin([20,60,0,60],run),-40);
  assert.equal(five.outcome({marks:[100,100,100,0,0],cs:9000},run),'贏咗 20 分');
  assert.equal(five.outcome({marks:[0,0,0,0,0],cs:10},run),'差 280 分');
  assert.equal(five.outcome({...run,cs:1036},run),'同分快 0.01 秒');
  assert.equal(five.outcome({...run,cs:1150},run),'同分慢 1.13 秒');
  assert.equal(five.outcome(run,run),'同分同時間');
});
