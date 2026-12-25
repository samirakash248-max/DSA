import type { Metadata } from "next";
import { JetBrains_Mono, Lexend, Plus_Jakarta_Sans } from "next/font/google";
import "./globals.css";

const jakartaSans = Plus_Jakarta_Sans({
  variable: "--font-sans-loaded",
  subsets: ["latin"],
});

const lexendDisplay = Lexend({
  variable: "--font-display-loaded",
  subsets: ["latin"],
});

const jetBrainsMono = JetBrains_Mono({
  variable: "--font-mono-loaded",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: {
    default: "DSA Path — Systematic Data Structures & Algorithms Roadmap",
    template: "%s | DSA Path",
  },
  description:
    "Master Data Structures and Algorithms systematically with an ordered roadmap, beginner-friendly concept guides, and curated LeetCode problems.",
};

const THEME_INIT_SCRIPT = `(function(){try{var v=localStorage.getItem("color-scheme");var c=(v==="light"||v==="dark")?v:"light dark";var ms=document.querySelectorAll('meta[name="color-scheme"]');var m=ms[0];if(!m){m=document.createElement("meta");m.name="color-scheme";document.head.appendChild(m);}m.content=c;for(var i=1;i<ms.length;i++){ms[i].remove();}}catch(e){}})();`;

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${jakartaSans.variable} ${lexendDisplay.variable} ${jetBrainsMono.variable} h-full antialiased`}
      suppressHydrationWarning
    >
      <head>
        <script dangerouslySetInnerHTML={{ __html: THEME_INIT_SCRIPT }} />
      </head>
      <body className="min-h-full flex flex-col bg-canvas text-ink">
        <a href="#main-content" className="skip-link visually-hidden">
          Skip to main content
        </a>
        {children}
      </body>
    </html>
  );
}
