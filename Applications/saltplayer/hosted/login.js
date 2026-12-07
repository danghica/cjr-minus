'use strict';
document.getElementById('login-form').addEventListener('submit',async event=>{
  event.preventDefault();const button=event.target.querySelector('button');button.disabled=true;
  const error=document.getElementById('login-error');error.textContent='';
  try{
    const response=await fetch('/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({username:document.getElementById('username').value,password:document.getElementById('password').value})});
    const data=await response.json();if(!response.ok)throw new Error(data.error||'Sign-in failed');location.assign('/');
  }catch(problem){error.textContent=problem.message;button.disabled=false;}
});
