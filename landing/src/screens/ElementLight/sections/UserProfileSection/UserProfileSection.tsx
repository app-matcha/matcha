import { Button } from "../../../../components/ui/button";
import { Card, CardContent } from "../../../../components/ui/card";

export const UserProfileSection = (): JSX.Element => {
  return (
    <Card className="w-full max-w-[390px] border-none shadow-none">
      <CardContent className="flex flex-col items-center justify-center gap-5 py-6">
        <div className="flex flex-col items-center justify-center w-full">
          <h1 className="font-heading-1 text-black text-center">
            Swipe. Eat. Repeat.
          </h1>

          <div className="flex flex-col items-center w-full mt-2">
            <p className="font-inter-medium text-dusty-gray text-center">
              Food discovery, made fun.
            </p>
          </div>
        </div>

        <Button 
          className="h-[30px] px-3 py-0 rounded-[100px] bg-black hover:bg-black/90"
          onClick={() => {
            const emailSection = document.getElementById('join-beta');
            emailSection?.scrollIntoView({ behavior: 'smooth' });
          }}
        >
          <span className="[font-family:'Inter_Variable-Medium',Helvetica] font-medium text-white text-sm tracking-[-0.14px] leading-[14px]">
            Join the Waitlist
          </span>
        </Button>
      </CardContent>
    </Card>
  );
};
