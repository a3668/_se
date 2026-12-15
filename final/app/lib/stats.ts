export type AttemptStats = { total: number; correct: number };

/** 正確率(整數百分比);沒有作答時回傳 0 */
export function correctRate({ total, correct }: AttemptStats): number {
	return total > 0 ? Math.round((correct / total) * 100) : 0;
}
