import { createFileRoute, Link } from "@tanstack/react-router";
import { ArrowLeft, ArrowRight, Mic, Quote, Volume2, BookMarked, Brain, Sparkles } from "lucide-react";

export const Route = createFileRoute("/activities")({
  component: Activities,
  head: () => ({
    meta: [
      { title: "Activities — ReadFlow" },
      { name: "description", content: "Pick a reading activity: fluency, comprehension, and playful word games." },
    ],
  }),
});

function Activities() {
  return (
    <main className="min-h-screen px-5 py-6 md:py-10">
      <div className="mx-auto max-w-5xl">
        <div className="flex items-center justify-between">
          <Link
            to="/dashboard"
            className="inline-flex items-center gap-2 rounded-full border-2 border-foreground bg-card px-4 py-2 text-sm font-semibold shadow-pop hover:translate-y-[2px] hover:shadow-none transition"
          >
            <ArrowLeft className="h-4 w-4" /> Back
          </Link>
          <h1 className="font-display text-2xl font-bold md:text-3xl">Activities</h1>
          <span className="chip"><Sparkles className="h-3.5 w-3.5" /> Pick a quest</span>
        </div>

        <Section title="Reading Fluency" color="bg-sun" emoji="🗣️">
          <ActivityRow
            icon={<Mic className="h-5 w-5" />}
            title="Read with Me"
            body="Read along with a voice model in karaoke style."
            tag="5 min"
            xp={20}
          />
          <ActivityRow
            icon={<Quote className="h-5 w-5" />}
            title="Punctuation & Expression"
            body="Place punctuation marks and hear the sentence read with tone."
            tag="7 min"
            xp={25}
          />
          <ActivityRow
            icon={<Volume2 className="h-5 w-5" />}
            title="Tongue Twister Challenge"
            body="Practice articulation and speed with fun tongue twisters."
            tag="3 min"
            xp={15}
            hot
          />
        </Section>

        <Section title="Comprehension" color="bg-leaf" emoji="🧠">
          <ActivityRow
            icon={<BookMarked className="h-5 w-5" />}
            title="Story Snippets"
            body='Listen to stories and answer "wh" questions.'
            tag="6 min"
            xp={20}
          />
          <ActivityRow
            icon={<Brain className="h-5 w-5" />}
            title="Picture & Predict"
            body="Look at the scene and guess what happens next."
            tag="4 min"
            xp={15}
          />
        </Section>
      </div>
    </main>
  );
}

function Section({ title, color, emoji, children }: { title: string; color: string; emoji: string; children: React.ReactNode }) {
  return (
    <section className="mt-8">
      <div className={`inline-flex items-center gap-2 rounded-full border-2 border-foreground ${color} px-5 py-2 font-display text-xl font-bold shadow-pop`}>
        <span>{emoji}</span> {title}
      </div>
      <div className="mt-4 grid gap-3">{children}</div>
    </section>
  );
}

function ActivityRow({
  icon, title, body, tag, xp, hot,
}: {
  icon: React.ReactNode; title: string; body: string; tag: string; xp: number; hot?: boolean;
}) {
  return (
    <div className="group flex items-center gap-4 rounded-3xl border-2 border-foreground bg-card p-4 shadow-pop transition hover:translate-y-[2px] hover:shadow-none md:p-5">
      <div className="grid h-12 w-12 shrink-0 place-items-center rounded-2xl border-2 border-foreground bg-cream-soft shadow-pop">
        {icon}
      </div>
      <div className="flex-1">
        <div className="flex flex-wrap items-center gap-2">
          <h3 className="font-display text-xl font-bold">{title}</h3>
          {hot && (
            <span className="rounded-full border-2 border-foreground bg-berry px-2 py-0.5 text-[10px] font-extrabold uppercase tracking-wider text-berry-foreground">
              Hot
            </span>
          )}
        </div>
        <p className="mt-0.5 text-sm text-muted-foreground">{body}</p>
        <div className="mt-2 flex flex-wrap gap-2 text-xs">
          <span className="rounded-full border-2 border-foreground bg-cream-soft px-2 py-0.5 font-semibold">⏱ {tag}</span>
          <span className="rounded-full border-2 border-foreground bg-sun px-2 py-0.5 font-semibold">+{xp} XP</span>
        </div>
      </div>
      <div className="grid h-10 w-10 shrink-0 place-items-center rounded-full border-2 border-foreground bg-primary text-primary-foreground shadow-pop transition group-hover:rotate-6">
        <ArrowRight className="h-4 w-4" strokeWidth={2.75} />
      </div>
    </div>
  );
}
