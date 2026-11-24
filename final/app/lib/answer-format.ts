import { answerKeys } from "./grading";

/** 把選項代號轉成顯示文字:是非題為「○ 對 / ✕ 錯」,選擇題為「(A) (C)」 */
export function formatAnswer(type: "choice" | "truefalse", keys: string): string {
	if (type === "truefalse") return keys === "T" ? "○ 對" : "✕ 錯";
	return [...answerKeys(keys)].map((k) => `(${k})`).join(" ");
}
