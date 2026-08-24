import Link from "next/link";

export default function Home() {
  return <main style={{padding:32,fontFamily:"system-ui",maxWidth:760,margin:"auto"}}>
    <p>💕 TOGETHER</p>
    <h1>A private space for two.</h1>
    <p>Secure couples chat, Question Date, memories, and video-date experiences.</p>
    <Link href="/login">Get started →</Link>
  </main>
}
