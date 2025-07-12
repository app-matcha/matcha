import {
  NavigationMenu,
  NavigationMenuItem,
  NavigationMenuLink,
  NavigationMenuList,
} from "../../../../components/ui/navigation-menu";

export const NavigationMenuSection = (): JSX.Element => {
  // Navigation items data
  const navItems = [
    { label: "How it works", href: "#how-it-works" },
    { label: "Join Beta", href: "#join-beta" },
    { label: "FAQ", href: "#faq" },
  ];

  return (
    <header className="w-full flex justify-center bg-white py-4">
      <div className="w-full max-w-[390px] flex items-center justify-between">
        {/* Brand Logo */}
        <div className="flex items-start">
          <h1 className="font-inter-bold  text-black   ">
            BiteSwipe®
          </h1>
        </div>

        {/* Navigation Menu */}
        <NavigationMenu>
          <NavigationMenuList className="flex space-x-6">
            {navItems.map((item, index) => (
              <NavigationMenuItem key={index}>
                <NavigationMenuLink
                  href={item.href}
                  className="font-inter-variable-medium  text-dusty-gray  text-center  "
                >
                  {item.label}
                </NavigationMenuLink>
              </NavigationMenuItem>
            ))}
          </NavigationMenuList>
        </NavigationMenu>
      </div>
    </header>
  );
};
