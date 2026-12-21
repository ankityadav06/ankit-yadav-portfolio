(() => {
  'use strict';
  const form=document.querySelector('#contact-form');
  if(!form)return;
  const button=form.querySelector('button[type="submit"]');
  const status=document.querySelector('#contact-status');
  const buttonLabel=button.querySelector('span');
  const nameInput=form.elements.full_name,emailInput=form.elements.email,messageInput=form.elements.message;
  let busy=false;
  function show(text,state){status.textContent=text;status.dataset.state=state;}
  for(const input of [nameInput,emailInput])input.addEventListener('input',()=>input.setCustomValidity(''));
  form.addEventListener('submit',async event=>{
    event.preventDefault();
    if(busy)return;
    const full_name=nameInput.value.trim(),email=emailInput.value.trim(),message=messageInput.value.trim();
    nameInput.setCustomValidity(full_name?'':'Please enter your full name.');
    emailInput.setCustomValidity(/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)?'':'Please enter a valid email address.');
    if(!form.reportValidity())return;
    if(form.elements.website.value){show('Unable to submit your message. Please try again.','error');return;}
    const cfg=window.PORTFOLIO_TOOLS_CONFIG||{};
    if(!cfg.url||!cfg.publishableKey){show('This form is temporarily unavailable. Please try again later.','error');return;}
    busy=true;button.disabled=true;button.setAttribute('aria-busy','true');buttonLabel.textContent='Sending…';status.textContent='';
    const controller=new AbortController(),timer=setTimeout(()=>controller.abort(),12000);
    try{
      const url=new URL('/rest/v1/contact',cfg.url);
      if(url.protocol!=='https:')throw Error('HTTPS required');
      const headers={'apikey':cfg.publishableKey,'Content-Type':'application/json','Prefer':'return=minimal'};
      if(cfg.publishableKey.startsWith('eyJ'))headers.Authorization='Bearer '+cfg.publishableKey;
      const response=await fetch(url,{method:'POST',headers,body:JSON.stringify({full_name,email,message:message||null}),signal:controller.signal});
      if(!response.ok)throw Error('Submission failed');
      form.reset();
      show('Thank you! Your form has been submitted successfully. I will get back to you within 24 hours.','success');
      form.before(status);
      form.remove();
      document.querySelector('.contact-page .page-title')?.remove();
      status.setAttribute('tabindex','-1');
      status.focus();
    }catch(error){
      show('I could not confirm your submission. Please try again later.','error');
    }finally{
      clearTimeout(timer);busy=false;button.disabled=false;button.removeAttribute('aria-busy');buttonLabel.textContent='Send message';
    }
  });
})();
