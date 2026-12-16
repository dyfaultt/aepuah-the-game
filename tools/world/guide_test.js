(function(){
 const verify=(ok,reason)=>{if(!ok)throw Error(reason)}
 let checks=0, photos=0, rooms=0
 try{
 const click=id=>find(id).click()
 const ends=(node,file)=>decodeURIComponent(find(node).src).endsWith('/'+file)
 for(const id of ids){
  pins[id].click()
  verify(find('picker').value===id && +find('number').textContent===all[id].code,'pin '+id)
  for(const [i,b] of [...find('ribbon').children].entries()){
   b.click()
   verify(ends('frame',list[i]==='Arrival'?all[id].arrival:'walks/final/'+id+'-'+list[i]+'.jpg'),'file '+id)
   photos++
  }
  if(id.startsWith('home')){
   click('earlier')
   verify(refining,'opening comparison')
   for(let i=0;i<5;i++){
    verify(ends('was','walks/bungalow-first/'+id+'-'+list[pos]+'.jpg')&&ends('frame','walks/final/'+id+'-'+list[pos]+'.jpg'),'comparison '+id)
    click('fwd');rooms++
   }
   click('earlier')
   verify(!refining,'closing comparison')
  }
 }
 click('pair')
 for(const s of guide.pairs){
  verify(ends('was','before/'+s+'.jpg')&&ends('frame','after/'+s+'.jpg'),'pair '+s)
  click('fwd');checks++
 }
 click('walk');pins.memorial.click();click('route')
 verify(getComputedStyle(find('trail')).display!=='none','invisible overlay')
 for(const leg of guide.legs){
  verify(ends('frame',all[leg.from].arrival)&&locationId===leg.from&&find('focusPath').getAttribute('d')===routePath(leg),'next '+leg.from)
  click('nextStop')
 }
 verify(locationId==='memorial','loop return')
 for(const leg of [...guide.legs].reverse()){
  click('lastStop')
  verify(ends('frame',all[leg.from].arrival)&&locationId===leg.from,'back '+leg.from)
 }
 pins.home00.click();verify(ends('frame',all.home00.arrival),'arrival pin')
 find('picker').value='dodge';find('picker').dispatchEvent(new Event('change'));verify(ends('frame',all.dodge.arrival),'arrival select')
 click('expand');verify(find('loupe').open,'enlarge');click('close')
 verify(photos===620&&checks===28&&rooms===190,'totals')
 document.body.textContent='PASS 54 pins, '+photos+' photos, '+rooms+' house pairs, '+checks+' exterior pairs, 54 route legs both ways, arrival select and enlarge.'
 }catch(e){document.body.textContent='FAIL '+e.message}
})()
