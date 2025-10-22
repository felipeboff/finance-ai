"use client";

import { Button } from "@/app/_components/ui/button";
import { useUser } from "@clerk/nextjs";

const AcquirePlanButton = () => {
  const { user } = useUser();
  const hasPremiumPlan = user?.publicMetadata.subscriptionPlan == "premium";
  if (hasPremiumPlan) {
    return (
      <Button
        className="w-full rounded-full font-bold"
        disabled
        variant="secondary"
      >
        Gerenciamento de plano indisponível
      </Button>
    );
  }
  return (
    <Button
      className="w-full rounded-full font-bold"
      disabled
      title="Integração com o Stripe desabilitada"
    >
      Assinatura indisponível
    </Button>
  );
};

export default AcquirePlanButton;
