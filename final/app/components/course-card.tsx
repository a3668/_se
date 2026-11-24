import { Link } from "react-router";

import { courseCardClass, courseCardFooterClass } from "../lib/ui";

type CourseCardProps = {
	/** 卡片主體連到哪裡 */
	to: string;
	name: string;
	description?: string | null;
	/** 標題下方的內容,例如章節數或作答統計 */
	children?: React.ReactNode;
	/** 虛線下方的資訊列;不傳就不顯示 */
	footer?: React.ReactNode;
};

/** 課程卡片:上緣 3px 墨線的試卷封面,底部用虛線隔出資訊列(規範 6.1) */
export function CourseCard({ to, name, description, children, footer }: CourseCardProps) {
	return (
		<li className={courseCardClass}>
			<Link to={to} className="group block flex-1 p-6 sm:p-7">
				<span className="font-serif text-2xl font-bold text-fg transition-colors duration-150 group-hover:text-accent motion-reduce:transition-none">
					{name}
				</span>
				{description && <p className="mt-2 text-secondary">{description}</p>}
				{children}
			</Link>
			{footer && <div className={courseCardFooterClass}>{footer}</div>}
		</li>
	);
}
