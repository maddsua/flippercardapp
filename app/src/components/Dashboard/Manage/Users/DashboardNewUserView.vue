<script setup lang="ts">
import type { User, UserPermissions } from '@/api_models';
import GenericButton from '@/components/App/Inputs/GenericButton.vue';
import GenericInput from '@/components/App/Inputs/GenericInput.vue';
import InputGroup from '@/components/App/Inputs/InputGroup.vue';
import InputLabel from '@/components/App/Inputs/InputLabel.vue';
import AppUiHeader from '@/components/App/Layout/AppUiHeader.vue';
import { useLanguage, intl } from '@/intl';
import { computed, reactive } from 'vue';
import UserPermissionsSet from './UserPermissionsSet.vue';
import InlineErrorMessage from '@/components/App/Messages/InlineErrorMessage.vue';
import InputRow from '@/components/App/Inputs/InputRow.vue';
import { useClient } from '@/api';
import { fmtTimeString } from '@/date';
import { router } from '@/router';

const lang = useLanguage();
const client = useClient();

const state = reactive({
	inputs: {
		username: '',
		password: '',
		permissions: {
			admin: false,
			user_management: false,
			content_editing: false,
		} satisfies UserPermissions,
	},
	busy: false,
	createdUser: null as User | null,
	error: null as string | null,
});

const formValid = computed(() => state.inputs.username.trim().length > 3);

const createUser = async () => {

	state.busy = true;

	const { data, error } = await client.users.create({
		credentials: {
			username: state.inputs.username.trim(),
			password: state.inputs.password,
		},
		permissions: state.inputs.permissions,
	});

	if (!data || error) {
		state.error = error?.message || 'Unable to create a user';
		state.busy = false;
		return;
	}

	state.createdUser = data;
	state.busy = false;
};

const backHref = '/dashboard/manage/users';
const exitView = () => router.push(backHref);

const validateUsername = (value: string | null) => value ? /^([a-z0-9]+[\-\_]?)+$/.test(value) : true;

</script>

<template>

	<AppUiHeader :backHref="backHref">

		<template v-slot:title>
			{{ intl(lang, {
				en: 'Create a new user',
				de: 'Nutzer hinzufügen',
				uk: 'Створити користувача',
			}) }}
		</template>

	</AppUiHeader>

	<div v-if="!state.createdUser" class="create-user-form">

		<div class="inputs-grid">

			<div class="column basic-info">

				<div class="label">
					Basic info
				</div>

				<InputGroup>

					<InputLabel variant="slick">

						<template v-slot:label>
							Login username
						</template>

						<GenericInput placeholder="exampleuser" v-model="state.inputs.username" :validate="validateUsername" />

					</InputLabel>

					<InputLabel variant="slick">

						<template v-slot:label>
							Password
						</template>

						<GenericInput placeholder="(leave empty to autogenerate)" v-model="state.inputs.password" />

					</InputLabel>

				</InputGroup>

			</div>

			<div class="column attributes">

				<div class="label">
					Attributes
				</div>

				<UserPermissionsSet v-model="state.inputs.permissions" />

			</div>

		</div>

		<InlineErrorMessage v-if="state.error">
			{{ state.error }}
		</InlineErrorMessage>

		<InputRow>
			<GenericButton :disabled="!formValid || state.busy" :spinner="state.busy" @click="createUser">
				{{ intl(lang, {
					en: 'Create user',
					de: 'Nutzer hinzufügen',
					uk: 'Додати коирстувача',
				}) }}  →
			</GenericButton>
		</InputRow>

	</div>

	<div v-else class="new-user-card">

		<div class="title">
			User created!
		</div>

		<div class="rows">
			<div class="row">
				<div class="label">Created</div>
				<div class="value">{{ fmtTimeString(state.createdUser.created) }}</div>
			</div>

			<div class="row">
				<div class="label">Username</div>
				<div class="value">{{ state.createdUser.credentials?.username || '???' }}</div>
			</div>

			<div class="row">
				<div class="label">Password</div>
				<div class="value">{{ state.createdUser.credentials?.password || '[REDACTED]' }}</div>
			</div>
		</div>

		<GenericButton variant="thin-wide" @click="exitView">
			{{ intl(lang, {
				en: 'Continue',
				de: 'Weiter',
				uk: 'Далі',
			}) }}  →
		</GenericButton>

	</div>

</template>

<style lang="scss" scoped>

.create-user-form {
	display: flex;
	flex-direction: column;
	gap: 2rem;
	justify-content: center;
	height: 100%;

	.inputs-grid {
		display: grid;
		grid-template-columns: 1fr 1fr;
		gap: 2rem;

		& > .column {
			display: flex;
			flex-direction: column;
			gap: 1rem;

			& > .label {
				font-size: 0.85rem;
			}
		}
	}
}

.new-user-card {
	display: flex;
	flex-direction: column;
	justify-content: center;
	height: 100%;
	gap: 2rem;

	.title {
		font-size: 2rem;
	}

	.rows {
		display: flex;
		flex-direction: column;
		border: 1px solid var(--app-theme-powder-trail);
		border-radius: 0.5rem;

		.row {
			display: grid;
			grid-template-columns: 30% 1fr;
			padding: 0.25rem 0.5rem;
			gap: 0.5rem;
			align-items: center;

			.label {
				font-size: 0.75rem;

				&::after {
					content: ":";
				}
			}

			.value {
				font-size: 0.75rem;
				max-width: 100%;
				overflow: hidden;
				word-break: break-all;
				font-weight: bold;
			}

			&:nth-child(2n) {
				background-color: var(--app-theme-ghostly-glow);
			}
		}
	}
}

</style>
