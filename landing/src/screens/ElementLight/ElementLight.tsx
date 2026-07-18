import { SiteHeader } from "./sections/SiteHeader";
import { HeroSection } from "./sections/HeroSection";
import { HowItWorksSection } from "./sections/HowItWorksSection";
import { FeaturesSection } from "./sections/FeaturesSection";
import { TestimonialsSection } from "./sections/TestimonialsSection";
import { WaitlistSection } from "./sections/WaitlistSection";
import { FaqSection } from "./sections/FaqSection";
import { SiteFooter } from "./sections/SiteFooter";

export const ElementLight = (): JSX.Element => {
  return (
    <main className="flex flex-col w-full overflow-x-hidden bg-white text-[#333333]">
      <SiteHeader />
      <HeroSection />
      <HowItWorksSection />
      <FeaturesSection />
      <TestimonialsSection />
      <WaitlistSection />
      <FaqSection />
      <SiteFooter />
    </main>
  );
};
