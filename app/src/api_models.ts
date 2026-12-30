import type { CardNode, ContentSummary } from "./content";

interface ContentEntryMeta extends ContentSummary {
	name: string;
	description?: string | null;
	visibility: ResourceVisibility;
	id: string;
	created: string;
	updated: string;
};

export type ResourceVisibility = 'PRIVATE' | 'HIDDEN' | 'PUBLIC';

export interface CollectionMeta extends ContentEntryMeta {
	content_updated?: string | null;
	size: number;
	theme_color?: string | null;
};

export interface CollectionSearchResult extends CollectionMeta {
	rank: number;
};

export interface CardDeckMeta extends ContentEntryMeta {
	collection_id: string;
	version_id?: string | null;
	size: number;
	collection_theme_color?: string | null;
};

export interface CardDeckContent {
	cards: CardNode[];
};

export interface CardDeck extends CardDeckMeta, CardDeckContent {
	labels: string[];
};

export interface Collection extends CollectionMeta {
	decks: CardDeckMeta[];
};

export interface AuthState {
	actor?: AuthActor | null;
	session?: AuthSession | null;
};

export interface AuthActor {
	id: string;
	name: string;
	permissions: UserPermissions;
};

export interface AuthSession {
	id: string;
	expires: string;
};

export interface UserPermissions {
	admin: boolean;
	content_editing: boolean;
	user_management: boolean;
};

export interface SignInParams {
	username: string;
	password: string;
};

export interface CollectionPatch extends ContentSummary {
	visibility: ResourceVisibility;
	theme_color?: string | null;
};

export interface CardDeckPatch {
	collection_id?: string | null;
	label?: string | null;
	summary?: ContentSummary | null;
	visibility?: ResourceVisibility | null;
	content?: CardDeckContentPatch | null;
};

export interface CardDeckContentPatch {
	cards: CardPatch[];
};

export interface CardPatch extends Omit<CardNode, 'id'> {
	id?: string | null;
};

export interface ImageMeta {
	id: string;
	created: string;
	mimetype: string;
	source_name: string;
	source_sha512_hash: string;
	data_sha512_hash: string;
	data_size: number;
};

interface CardDeckVersionMetaBase {
	id: string;
	created: string;
	deck_id: string;
	card_count: number;
	is_latest: boolean;
	label?: string | null;
};

export interface CardDeckVersionMeta extends CardDeckVersionMetaBase {
	summary?: ContentSummary | null;
};

export interface CardDeckVersionContent extends CardDeckContent {
	summary: ContentSummary;
};

export interface CardDeckVersion extends CardDeckVersionMetaBase {
	content: CardDeckVersionContent;
};

export interface User {
	id: string;
	created: string;
	username: string;
	permissions: UserPermissions;
	credentials?: UserCredentials;
}

export interface UserPermissions {
	admin: boolean;
	content_editing: boolean;
	user_management: boolean;
};

export interface UserCredentials {
	username: string;
	password: string;
};

export interface UserPatch {
	credentials: UserCredentials
	permissions: Partial<UserPermissions>;
};

export interface UserPermissionsPatch {
	permissions: UserPermissions;
};

export interface UserPasswordPatch {
	password: string;
};
