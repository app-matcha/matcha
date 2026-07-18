import { useState, type CSSProperties } from "react";
import { scrollToId } from "../../../lib/scroll";

type Restaurant = {
  id: number;
  name: string;
  emoji: string;
  rating: string;
  tags: string[];
  gradient: string;
};

// Ordered top of the stack -> bottom (the order cards get swiped away).
const RESTAURANTS: Restaurant[] = [
  {
    id: 1,
    name: "Ramen Republic",
    emoji: "🍜",
    rating: "4.8",
    tags: ["Japanese", "$$", "0.4 km"],
    gradient: "linear-gradient(160deg,#FFF0E9,#FF6B35)",
  },
  {
    id: 2,
    name: "Slice Society",
    emoji: "🍕",
    rating: "4.7",
    tags: ["Pizza", "$", "1.2 km"],
    gradient: "linear-gradient(160deg,#FFF8E4,#FFD166)",
  },
  {
    id: 3,
    name: "Taco Verde",
    emoji: "🌮",
    rating: "4.9",
    tags: ["Mexican", "$$", "0.8 km"],
    gradient: "linear-gradient(160deg,#E5F7F5,#2EC4B6)",
  },
];

const heroBackground: CSSProperties = {
  background:
    "radial-gradient(600px 400px at 15% 10%, rgba(255,209,102,0.25), transparent 70%)," +
    "radial-gradient(700px 500px at 90% 30%, rgba(46,196,182,0.18), transparent 70%)," +
    "radial-gradient(500px 400px at 60% 100%, rgba(255,107,53,0.12), transparent 70%)," +
    "#FFFFFF",
};

const SwipeDeck = (): JSX.Element => {
  const [swiped, setSwiped] = useState<Record<number, "l" | "r">>({});
  const [likes, setLikes] = useState(0);

  const remaining = RESTAURANTS.filter((r) => !swiped[r.id]);
  const deckEmpty = remaining.length === 0;

  const swipe = (dir: "l" | "r") => {
    const top = remaining[0];
    if (!top) return;
    setSwiped((s) => ({ ...s, [top.id]: dir }));
    if (dir === "r") setLikes((l) => l + 1);
  };

  const reset = () => {
    setSwiped({});
    setLikes(0);
  };

  const cardStyle = (r: Restaurant): CSSProperties => {
    const base: CSSProperties = {
      position: "absolute",
      inset: 0,
      transition:
        "transform .35s var(--ease-out-expo), opacity .35s ease",
    };
    const dir = swiped[r.id];
    if (dir) {
      const d = dir === "r" ? 1 : -1;
      return {
        ...base,
        transform: `translateX(${d * 480}px) rotate(${d * 24}deg)`,
        opacity: 0,
        zIndex: 30,
        pointerEvents: "none",
      };
    }
    const depth = remaining.indexOf(r);
    return {
      ...base,
      transform: `translateY(${depth * 14}px) scale(${1 - depth * 0.05})`,
      zIndex: 20 - depth,
    };
  };

  return (
    <div className="flex flex-col items-center gap-6 flex-[1_1_340px] min-w-[300px] animate-rise [animation-delay:120ms]">
      <div className="relative w-[300px] h-[400px]">
        {RESTAURANTS.map((r) => (
          <div key={r.id} style={cardStyle(r)}>
            <div className="absolute inset-0 flex flex-col bg-white rounded-2xl shadow-[0_12px_32px_rgba(0,0,0,0.12)] overflow-hidden">
              <div
                className="flex items-center justify-center flex-1 text-[96px]"
                style={{ background: r.gradient }}
              >
                {r.emoji}
              </div>
              <div className="flex flex-col gap-2 px-5 py-[18px]">
                <div className="flex items-baseline justify-between gap-2">
                  <span className="font-poppins font-semibold text-xl text-matcha-ink">
                    {r.name}
                  </span>
                  <span className="text-sm font-semibold text-matcha-orange">
                    ★ {r.rating}
                  </span>
                </div>
                <div className="flex gap-2">
                  {r.tags.map((tag) => (
                    <span
                      key={tag}
                      className="px-2.5 py-1 rounded-full bg-[#F5F5F5] text-xs font-medium text-[#777777]"
                    >
                      {tag}
                    </span>
                  ))}
                </div>
              </div>
            </div>
          </div>
        ))}

        {deckEmpty && (
          <div className="absolute inset-0 z-40 flex flex-col items-center justify-center gap-3.5 bg-[#FFF8E4] rounded-2xl border-2 border-dashed border-matcha-yellow animate-pop-in">
            <span className="text-[56px]">🎉</span>
            <span className="font-baloo font-bold text-2xl text-matcha-ink">
              Great taste!
            </span>
            <span className="text-sm font-medium text-[#777777]">
              You liked {likes} {likes === 1 ? "spot" : "spots"}
            </span>
            <button
              type="button"
              onClick={reset}
              className="h-11 px-5 rounded-full bg-matcha-orange text-white font-semibold text-sm cursor-pointer hover:bg-matcha-orange-dark active:scale-95 transition"
            >
              Swipe again
            </button>
          </div>
        )}
      </div>

      <div className="flex gap-5">
        <button
          type="button"
          onClick={() => swipe("l")}
          title="Pass"
          aria-label="Pass"
          className="flex items-center justify-center w-14 h-14 rounded-full bg-white text-[#999999] text-[22px] cursor-pointer shadow-[0_6px_16px_rgba(0,0,0,0.12)] transition-transform hover:text-[#E74C3C] hover:scale-105 active:scale-95"
        >
          ✕
        </button>
        <button
          type="button"
          onClick={() => swipe("r")}
          title="Like"
          aria-label="Like"
          className="flex items-center justify-center w-14 h-14 rounded-full bg-matcha-orange text-white text-[22px] cursor-pointer shadow-[0_8px_20px_rgba(255,107,53,0.4)] transition-all hover:bg-matcha-orange-dark hover:scale-105 active:scale-95"
        >
          ♥
        </button>
      </div>
      <span className="text-[13px] font-medium text-[#999999]">
        Try it, swipe the deck
      </span>
    </div>
  );
};

export const HeroSection = (): JSX.Element => {
  return (
    <section className="relative flex justify-center" style={heroBackground}>
      <div className="flex flex-wrap items-center gap-12 w-full max-w-[1120px] px-6 pt-[72px] pb-24">
        <div className="flex flex-col gap-7 flex-[1_1_420px] min-w-[300px] animate-rise">
          <h1
            className="m-0 font-poppins font-bold leading-[1.05] tracking-[-0.03em] text-matcha-ink"
            style={{ fontSize: "clamp(48px,7vw,76px)" }}
          >
            <span className="text-matcha-orange">Swipe.</span>
            <br />
            <span className="text-matcha-mint">Eat.</span>
            <br />
            Repeat.
          </h1>
          <p className="m-0 max-w-[400px] text-lg font-normal leading-[1.55] text-[#777777] text-pretty">
            Stop scrolling lists. Swipe through nearby restaurants like you're
            matching. Your next favorite meal is three swipes away.
          </p>
          <div className="flex flex-wrap items-center gap-x-5 gap-y-2.5 mt-2">
            <span className="text-[11px] font-semibold tracking-[0.1em] uppercase text-[#999999]">
              As seen in
            </span>
            {["Eater", "Time Out", "Visão", "Sabor"].map((name) => (
              <span
                key={name}
                className="font-poppins font-semibold text-[15px] text-[#BBBBBB]"
              >
                {name}
              </span>
            ))}
          </div>
        </div>

        <SwipeDeck />
      </div>
    </section>
  );
};
