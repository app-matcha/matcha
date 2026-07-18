import { useEffect, useRef, useState } from "react";
import type { CSSProperties, ReactNode } from "react";
import Autoplay from "embla-carousel-autoplay";
import {
  Carousel,
  CarouselContent,
  CarouselItem,
  type CarouselApi,
} from "../../../components/ui/carousel";
import { cn } from "../../../lib/utils";

// Allow CSS custom properties (used by the `bob` keyframe) in inline styles.
type CSSVars = CSSProperties & Record<`--${string}`, string>;

type Step = {
  title: string;
  desc: string;
  iconBg: string;
  iconColor: string;
  rotate: string;
  delay: string;
  icon: ReactNode;
};

const STEPS: Step[] = [
  {
    title: "Swipe.",
    desc: "Swipe through nearby eats as easily as matching. Right to like, left to pass.",
    iconBg: "#FFF0E9",
    iconColor: "#FF6B35",
    rotate: "-4deg",
    delay: "0s",
    icon: (
      <svg
        width="28"
        height="28"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <rect x="6" y="3" width="12" height="18" rx="2" />
        <path d="M10 18h4" />
      </svg>
    ),
  },
  {
    title: "Save.",
    desc: "Save tasty picks for tonight's craving or future food adventures.",
    iconBg: "#FFF8E4",
    iconColor: "#e0a72e",
    rotate: "3deg",
    delay: ".4s",
    icon: (
      <svg
        width="28"
        height="28"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <path d="M19 21l-7-4-7 4V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z" />
      </svg>
    ),
  },
  {
    title: "Eat.",
    desc: "Pick, decide, and go fast. No endless scrolling, no group-chat debates.",
    iconBg: "#E5F7F5",
    iconColor: "#2EC4B6",
    rotate: "-3deg",
    delay: ".8s",
    icon: (
      <svg
        width="28"
        height="28"
        viewBox="0 0 24 24"
        fill="none"
        stroke="currentColor"
        strokeWidth={2}
        strokeLinecap="round"
        strokeLinejoin="round"
      >
        <path d="M3 2v7c0 1.1.9 2 2 2h4a2 2 0 0 0 2-2V2" />
        <path d="M7 2v20" />
        <path d="M21 15V2a5 5 0 0 0-5 5v6c0 1.1.9 2 2 2h3zm0 0v7" />
      </svg>
    ),
  },
];

const StepCard = ({ step }: { step: Step }): JSX.Element => (
  <div className="flex flex-col gap-4 h-full px-7 py-8 bg-white rounded-2xl shadow-[0_4px_12px_rgba(0,0,0,0.05)]">
    <div
      className="flex items-center justify-center w-16 h-16 rounded-full animate-bob"
      style={
        {
          background: step.iconBg,
          color: step.iconColor,
          "--r": step.rotate,
          animationDelay: step.delay,
        } as CSSVars
      }
    >
      {step.icon}
    </div>
    <h3 className="m-0 font-poppins font-semibold text-[22px] text-matcha-ink">
      {step.title}
    </h3>
    <p className="m-0 text-base leading-[1.5] text-[#595959] text-pretty">
      {step.desc}
    </p>
  </div>
);

// Mobile-only self-cycling carousel of the steps.
const StepCarousel = (): JSX.Element => {
  const [api, setApi] = useState<CarouselApi>();
  const [selected, setSelected] = useState(0);
  const [count, setCount] = useState(STEPS.length);

  // No autoplay for users who prefer reduced motion (they can still swipe).
  const [reduceMotion] = useState(
    () =>
      typeof window !== "undefined" &&
      window.matchMedia("(prefers-reduced-motion: reduce)").matches,
  );
  const autoplay = useRef(
    Autoplay({ delay: 3200, stopOnInteraction: false }),
  );

  useEffect(() => {
    if (!api) return;
    const sync = () => {
      setCount(api.scrollSnapList().length);
      setSelected(api.selectedScrollSnap());
    };
    sync();
    api.on("select", sync);
    api.on("reInit", sync);
    return () => {
      api.off("select", sync);
      api.off("reInit", sync);
    };
  }, [api]);

  return (
    <div>
      <Carousel
        setApi={setApi}
        opts={{ loop: true }}
        plugins={reduceMotion ? [] : [autoplay.current]}
        aria-label="How Matcha works"
      >
        <CarouselContent>
          {STEPS.map((step) => (
            <CarouselItem key={step.title}>
              <StepCard step={step} />
            </CarouselItem>
          ))}
        </CarouselContent>
      </Carousel>

      <div className="flex justify-center gap-1.5 mt-6">
        {Array.from({ length: count }).map((_, i) => (
          <button
            key={i}
            type="button"
            onClick={() => api?.scrollTo(i)}
            aria-label={`Show ${STEPS[i]?.title ?? `step ${i + 1}`}`}
            aria-current={selected === i}
            className="p-2"
          >
            <span
              className={cn(
                "block h-2 rounded-full transition-all duration-300",
                selected === i ? "w-6 bg-matcha-orange" : "w-2 bg-black/25",
              )}
            />
          </button>
        ))}
      </div>
    </div>
  );
};

export const HowItWorksSection = (): JSX.Element => {
  // Mount the carousel only on mobile so autoplay never runs on a hidden grid.
  const [isMobile, setIsMobile] = useState(
    () =>
      typeof window !== "undefined" &&
      window.matchMedia("(max-width: 767px)").matches,
  );
  useEffect(() => {
    const mq = window.matchMedia("(max-width: 767px)");
    const onChange = () => setIsMobile(mq.matches);
    mq.addEventListener("change", onChange);
    return () => mq.removeEventListener("change", onChange);
  }, []);

  return (
    <section id="how-it-works" className="flex justify-center bg-[#F5F5F5]">
      <div className="flex flex-col gap-10 w-full max-w-[1120px] px-6 py-[88px]">
        <div className="flex flex-col gap-2">
          <span className="font-baloo font-semibold text-[15px] text-matcha-orange">
            How it works
          </span>
          <h2
            className="m-0 font-poppins font-semibold tracking-[-0.02em] leading-[1.2] text-matcha-ink text-balance"
            style={{ fontSize: "clamp(28px,4vw,40px)" }}
          >
            Dinner, decided in seconds.
          </h2>
        </div>

        {isMobile ? (
          <StepCarousel />
        ) : (
          <div className="grid grid-cols-[repeat(auto-fit,minmax(260px,1fr))] gap-6">
            {STEPS.map((step) => (
              <StepCard key={step.title} step={step} />
            ))}
          </div>
        )}
      </div>
    </section>
  );
};
