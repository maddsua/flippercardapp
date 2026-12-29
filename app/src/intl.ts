import { useStorage } from "./storage/storage";

export const appLanguages = [
	{
		code: 'en',
		lang: 'English'
	},
	{
		code: 'de',
		lang: 'Deutsch'
	},
	{
		code: 'uk',
		lang: 'Українська'
	},
] as const;

const store = useStorage();

export const defaultLang = appLanguages[0].code;

export const useLanguage = (): string => {
	return store.preferences.language.load() || navigator.language.split('-')[0] || defaultLang;
};

export const intl = (lang: string, content: Record<string, string>): string => {
	return content[lang] ?? content[defaultLang] ?? Object.entries(content)?.[0]?.[1];
};
