<script setup lang="ts">
import AppUiHeader from '@/components/App/Layout/AppUiHeader.vue';
import { useLanguage, intl } from '@/intl';
import { onMounted, reactive } from 'vue';
import { useClient, type Pagination } from '@/api';
import { useRouter } from 'vue-router';
import GenericButton from '@/components/App/Inputs/GenericButton.vue';
import type { User } from '@/api_models';
import { genericPageState, pageControls } from '@/dataloader';
import UserListEntry from './UserListEntry.vue';
import UsersList from './UsersList.vue';
import LoadingMessage from '@/components/App/Messages/LoadingMessage.vue';
import InlineErrorMessage from '@/components/App/Messages/InlineErrorMessage.vue';

const router = useRouter();
const client = useClient();
const lang = useLanguage();

const state = reactive({
	page: genericPageState<User>()
});

const { more: loadMore } = pageControls<User>(state.page, async (pagination: Pagination) => {
	return await client.users.list(pagination);
});

onMounted(loadMore);

const openInspectUser = (id: string) => {
	router.push(`/dashboard/manage/users/${id}`);
};

const openCreateUser = () => {
	router.push(`/dashboard/manage/users/new`);
};

</script>

<template>

	<AppUiHeader backHref="/dashboard">

		<template v-slot:title>
			{{ intl(lang, {
				en: 'Manage users',
				de: 'Nutzer Verwalten',
				uk: 'Керування користувачами',
			}) }}
		</template>

		<template  v-slot:actions>
			<GenericButton variant="thin" theme="green" @click="openCreateUser">
				+ Add user
			</GenericButton>
		</template>

	</AppUiHeader>

	<InlineErrorMessage v-if="state.page.error">
		<template v-slot:title>
			Failed to load user list
		</template>
		{{ state.page.error }}
	</InlineErrorMessage>

	<LoadingMessage v-else-if="!state.page.ready">
		{{ intl(lang, {
			en: 'Loading users...',
			uk: 'Завантажуємо користувачів...',
			de: 'Nutzer laden...'
		}) }}
	</LoadingMessage>

	<template v-else>

		<UsersList>
			<UserListEntry v-for="entry of state.page.entries" :entry="entry" @click="openInspectUser(entry.id)" />
		</UsersList>

		<div v-if="state.page.has_next" class="actions">
			<GenericButton theme="green" variant="thin" @click="loadMore">
				Load more
			</GenericButton>
		</div>

	</template>

</template>

<style lang="scss" scoped>
	.actions {
		display: flex;
		flex-flow: row nowrap;
		justify-content: center;
		align-items: center;
	}
</style>
