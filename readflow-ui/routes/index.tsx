import { createFileRoute, Link } from "@tanstack/react-router";
import { Mascot } from "@/components/readflow/Mascot";
import { Sparkles, BookOpen, Trophy, Mic, Flame } from "lucide-react";

export const Route = createFileRoute("/")({
  component: Index,
  head: () => ({
    meta: [
      { title: "ReadFlow — The Reading Companion for Fluency" },
      { name: "description", content: "A dyslexia-friendly, gamified reading companion. Step by step, word by word." },
    ],
  }),
});

function Index() {
  return (
    <main className="relative min-h-screen overflow-hidden px-5 py-8 md:py-12">
      {/* Soft background blobs */}
      <div aria-hidden className="pointer-events-none absolute -top-32 -right-24 h-[480px] w-[480px] rounded-full bg-sun opacity-30 blur-3xl animate-pulse" />
      <div aria-hidden className="pointer-events-none absolute -bottom-40 -left-24 h-[560px] w-[560px] rounded-full bg-berry opacity-15 blur-3xl" />

      {/* Nav */}
      <nav className="relative z-10 mx-auto flex max-w-6xl items-center justify-between">
        <div className="flex items-center gap-2">
          <div className="grid h-10 w-10 place-items-center rounded-2xl border-2 border-foreground bg-sun shadow-pop">
            <BookOpen className="h-5 w-5" strokeWidth={2.5} />
          </div>
          <span className="font-display text-2xl font-bold">ReadFlow</span>
        </div>
        <div className="hidden gap-2 md:flex">
          <span className="chip"><Sparkles className="h-3.5 w-3.5" /> Dyslexia-friendly</span>
        </div>
        <Link
          to="/dashboard"
          className="rounded-full border-2 border-foreground bg-card px-4 py-2 text-sm font-semibold shadow-pop hover:translate-y-[2px] hover:shadow-none transition"
        >
          Sign in
        </Link>
      </nav>

      {/* Hero */}
      <section className="relative z-10 mx-auto mt-10 grid max-w-6xl gap-12 md:mt-16 md:grid-cols-2 md:items-center">
        <div>
          <div className="mb-5 inline-flex items-center gap-2 rounded-full border border-berry/30 bg-berry/10 px-4 py-1.5 text-sm font-semibold tracking-wide text-berry">
            <span className="relative flex h-2 w-2">
              <span className="absolute inline-flex h-full w-full animate-ping rounded-full bg-berry opacity-75" />
              <span className="relative inline-flex h-2 w-2 rounded-full bg-berry" />
            </span>
            LEARNING, REIMAGINED
          </div>

          <h1 className="font-display text-5xl font-bold leading-[1.05] md:text-7xl">
            Step by step,
            <br />
            <span className="italic text-primary underline decoration-sun decoration-[8px] underline-offset-[6px]">
              word by word.
            </span>
          </h1>

          <p className="mt-6 max-w-xl text-lg font-light leading-relaxed text-muted-foreground md:text-xl">
            ReadFlow listens as you read aloud, gives gentle real-time feedback, and turns
            practice into a playful quest. Built for kids who learn differently.
          </p>

          <div className="mt-8 flex flex-wrap gap-4">
            <Link to="/dashboard" className="btn-soft-primary">
              Get started — it's free
            </Link>
            <Link to="/activities" className="btn-soft-ghost">
              Try a reading game
            </Link>
          </div>

          <div className="mt-10 flex items-center gap-6 border-t border-foreground/10 pt-6">
            <div className="flex -space-x-3">
              <span className="grid h-11 w-11 place-items-center rounded-full border-2 border-background bg-sun text-xs font-bold">2.4k</span>
              <span className="grid h-11 w-11 place-items-center rounded-full border-2 border-background bg-leaf text-xs font-bold">98%</span>
              <span className="grid h-11 w-11 place-items-center rounded-full border-2 border-background bg-sky font-display text-xs font-bold">OD</span>
            </div>
            <p className="text-sm font-medium text-muted-foreground">
              Trusted by <span className="font-bold text-foreground">2,400+</span> young readers
              <br />with OpenDyslexic support.
            </p>
          </div>
        </div>

        {/* Floating mascot card */}
        <div className="relative">
          <div aria-hidden className="absolute -right-12 top-20 -z-10 h-24 w-24 rotate-12 rounded-3xl bg-sun animate-spin-slow" />
          <div aria-hidden className="absolute -left-16 bottom-10 -z-10 h-16 w-16 rounded-full bg-leaf animate-bounce" />

          <div className="relative rounded-[40px] border border-border/40 bg-card p-8 shadow-[0_32px_64px_-16px_rgba(45,36,36,0.18)] animate-float md:p-10">
            <div className="absolute -left-4 -top-4 -rotate-3 rounded-2xl border-2 border-foreground bg-primary px-5 py-2 font-bold text-primary-foreground shadow-lg">
              Level 4 <span className="animate-pulse">✨</span>
            </div>
            <div className="absolute -right-4 -top-4 rotate-3 rounded-2xl border-2 border-foreground bg-foreground px-5 py-2 font-bold text-leaf shadow-lg">
              +120 XP
            </div>

            <div className="flex flex-col items-center space-y-6 text-center">
              <div className="relative">
                <div aria-hidden className="absolute inset-0 rounded-full bg-sun opacity-50 blur-2xl" />
                <div className="relative grid h-44 w-44 place-items-center overflow-hidden rounded-full border-4 border-foreground bg-cream-soft">
                  <Mascot size={150} />
                </div>
              </div>

              <div>
                <h3 className="font-display text-3xl font-bold">Hi, I'm Flo!</h3>
                <p className="mt-1 text-muted-foreground">Your reading buddy. Ready when you are.</p>
              </div>

              <div className="w-full rounded-3xl border-2 border-dashed border-foreground/15 bg-background/60 p-5">
                <div className="mb-3 flex items-center justify-between">
                  <span className="text-xs font-bold uppercase tracking-widest text-muted-foreground">Daily streak</span>
                  <span className="flex items-center gap-1 text-sm font-bold text-berry">
                    <Flame className="h-4 w-4" /> 7 days
                  </span>
                </div>
                <div className="h-3 w-full overflow-hidden rounded-full border border-foreground/10 bg-card p-0.5">
                  <div className="h-full rounded-full bg-leaf animate-progress" />
                </div>
              </div>

              <button className="flex w-full items-center justify-center gap-2 rounded-2xl bg-sun py-4 font-bold text-foreground shadow-md transition-transform hover:scale-[1.02]">
                <Mic className="h-4 w-4" /> Read with me
              </button>
            </div>

            <div className="absolute -bottom-5 -right-6 rotate-6 rounded-full border-4 border-background bg-sky px-5 py-2.5 font-bold shadow-xl">
              <Trophy className="mr-1 inline h-4 w-4" /> New badge!
            </div>
          </div>
        </div>
      </section>

      {/* Feature cards */}
      <section className="relative z-10 mx-auto mt-24 grid max-w-6xl gap-5 md:grid-cols-3">
        <FeatureCard color="bg-sun" title="Read with Me" body="Karaoke-style read-alongs that match your pace, with friendly voice guides." emoji="🎤" />
        <FeatureCard color="bg-leaf" title="Tongue Twisters" body="Silly challenges that build articulation and confidence — one giggle at a time." emoji="👅" />
        <FeatureCard color="bg-sky" title="Story Snippets" body="Bite-sized stories with playful 'wh' questions to grow comprehension." emoji="📚" />
      </section>

      <footer className="relative z-10 mx-auto mt-20 max-w-6xl border-t border-foreground/10 pt-6 text-center text-xs font-medium uppercase tracking-[0.2em] text-muted-foreground">
        Made with care for every kind of reader · © ReadFlow
      </footer>
    </main>
  );
}

function FeatureCard({ color, title, body, emoji }: { color: string; title: string; body: string; emoji: string }) {
  return (
    <div className="rounded-3xl border border-border/40 bg-card p-6 shadow-[0_12px_32px_-12px_rgba(45,36,36,0.12)] transition hover:-translate-y-1 hover:shadow-[0_20px_40px_-12px_rgba(45,36,36,0.18)]">
      <div className={`mb-4 grid h-14 w-14 place-items-center rounded-2xl ${color} text-2xl shadow-md`}>
        {emoji}
      </div>
      <h3 className="font-display text-2xl font-bold">{title}</h3>
      <p className="mt-2 text-muted-foreground">{body}</p>
    </div>
  );
}
