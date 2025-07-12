import { ActionButtonSection } from "./sections/ActionButtonSection";
import { DashboardWrapperSection } from "./sections/DashboardWrapperSection";
import { DataVisualizationSection } from "./sections/DataVisualizationSection";
import { FooterSection } from "./sections/FooterSection";
import { HeaderSection } from "./sections/HeaderSection/HeaderSection";
import { MainContentSection } from "./sections/MainContentSection";
import { NavigationMenuSection } from "./sections/NavigationMenuSection";
import { NotificationSection } from "./sections/NotificationSection";
import { UserProfileSection } from "./sections/UserProfileSection";
import { SectionDivider } from "../../components/ui/section-divider";

export const ElementLight = (): JSX.Element => {
  return (
    <main className="flex flex-col w-full max-w-[390px] mx-auto bg-white">
      <div className="flex flex-col w-full px-5">
        <NavigationMenuSection />
        <UserProfileSection />
        
        {/* 1st section: Swipe, Save, Eat */}
        <DashboardWrapperSection />
        <SectionDivider />
        
        {/* 2nd section: Decision relief, Personalized vibes, Social & fun */}
        <NotificationSection />
        <SectionDivider />
        
        {/* 3rd section: Foodies approve */}
        <ActionButtonSection />
        <SectionDivider />
        
        {/* 4th section: Get early access */}
        <DataVisualizationSection />
        <SectionDivider />
        
        {/* 5th section: Sponsors */}
        <HeaderSection />
        <SectionDivider />
        
        {/* 6th section: Accordion */}
        <MainContentSection />
        <SectionDivider />
      </div>
      
      {/* 7th section: Footer */}
      <FooterSection />
    </main>
  );
};
