import { Button } from "../../../../components/ui/button";
import { Card, CardContent } from "../../../../components/ui/card";
import { Input } from "../../../../components/ui/input";

export const DataVisualizationSection = (): JSX.Element => {
  return (
    <Card id="join-beta" className="w-full max-w-[390px] rounded-none pt-10">
      <CardContent className="flex flex-col items-start justify-center gap-10 p-0">
        <div className="flex flex-col items-start justify-center">          <h2 className="font-heading-2 text-black">
            Get early access.
          </h2>
          <p className="font-heading-2 text-dusty-gray">
            Bite sooner. No spam.
          </p>
        </div>

        <div className="flex flex-col items-start gap-2.5 w-full">
          <Input
            className="h-10 bg-gallery rounded-[10px] p-3 font-input text-dusty-gray"
            placeholder="name@matcha.com"
          />
          <Button className="h-10 w-full bg-black rounded-[10px] font-button text-white">
            Enter your email
          </Button>
        </div>
      </CardContent>
    </Card>
  );
};
