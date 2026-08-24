import Link from "next/link";
export default function Dashboard(){
 return <main style={{padding:24,maxWidth:900,margin:'auto',fontFamily:'system-ui'}}>
   <p>💕 TOGETHER</p><h1>Your private couple space</h1>
   <div style={{display:'grid',gap:12}}>
    <Link href="/question-date">💌 Question Date</Link>
    <Link href="/memories">✨ Memories</Link>
    <Link href="/call">📹 Video Date</Link>
   </div>
 </main>
}
