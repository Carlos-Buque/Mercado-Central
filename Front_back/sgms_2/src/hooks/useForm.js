import { useState } from "react";

export function useForm(inicial) {
  const [f, setF] = useState(inicial);
  const set = (k) => (e) => setF((x) => ({ ...x, [k]: e.target.value }));
  const reset = () => setF(inicial);
  return [f, set, reset, setF];
}
