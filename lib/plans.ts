export const PLANS = {
  free: { code: "free", name: "Free", monthlyPricePaise: 0, maxEmployees: 5 },
  starter: { code: "starter", name: "Starter", monthlyPricePaise: 100000, maxEmployees: 10 },
  growth: { code: "growth", name: "Growth", monthlyPricePaise: 199900, maxEmployees: 30 },
  business: { code: "business", name: "Business", monthlyPricePaise: 499900, maxEmployees: 100 },
} as const;
export type PlanCode = keyof typeof PLANS;
export function canAddEmployee(plan: PlanCode, activeEmployees: number) {
  return activeEmployees < PLANS[plan].maxEmployees;
}
export function getPlanForPrice(plan: PlanCode) {
  const item = PLANS[plan];
  return { ...item, monthlyPriceRupees: item.monthlyPricePaise / 100 };
}
