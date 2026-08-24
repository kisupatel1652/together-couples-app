'use client';
import { useState } from 'react';
import { createClient } from '@supabase/supabase-js';

export default function Login(){
 const [email,setEmail]=useState(''); const [password,setPassword]=useState(''); const [msg,setMsg]=useState('');
 const supabase=createClient(process.env.NEXT_PUBLIC_SUPABASE_URL!,process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY!);
 async function signUp(){const {error}=await supabase.auth.signUp({email,password});setMsg(error?.message||'Check your email to confirm your account.');}
 async function signIn(){const {error}=await supabase.auth.signInWithPassword({email,password});setMsg(error?.message||'Signed in.');}
 return <main style={{padding:24,maxWidth:420,margin:'auto',fontFamily:'system-ui'}}>
   <h1>💕 Together</h1><p>Create your private account.</p>
   <input aria-label="Email" placeholder="Email" value={email} onChange={e=>setEmail(e.target.value)} style={{display:'block',width:'100%',padding:12,margin:'8px 0'}}/>
   <input aria-label="Password" type="password" placeholder="Password" value={password} onChange={e=>setPassword(e.target.value)} style={{display:'block',width:'100%',padding:12,margin:'8px 0'}}/>
   <button onClick={signUp} style={{padding:12,marginRight:8}}>Create account</button>
   <button onClick={signIn} style={{padding:12}}>Sign in</button><p>{msg}</p>
 </main>
}
