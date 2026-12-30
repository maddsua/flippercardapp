<script setup lang="ts">
import type { User, UserPermissions } from "@/api_models";
import AppUiHeader from "@/components/App/Layout/AppUiHeader.vue";
import { useLanguage, intl } from "@/intl";
import { onMounted, reactive } from "vue";
import InlineErrorMessage from "@/components/App/Messages/InlineErrorMessage.vue";
import { useClient } from "@/api";
import { useRoute } from "vue-router";
import LoadingMessage from "@/components/App/Messages/LoadingMessage.vue";
import UserPermissionsSet from "./UserPermissionsSet.vue";
import GenericButton from "@/components/App/Inputs/GenericButton.vue";
import { fmtDateString } from "@/date";
import GenericInput from "@/components/App/Inputs/GenericInput.vue";
import InputRow from "@/components/App/Inputs/InputRow.vue";
import { router } from "@/router";

const lang = useLanguage();
const route = useRoute();
const client = useClient();

const state = reactive({
	user: {
		ready: false,
		entry: null as User | null,
		error: null as string | null,
	},
	permissions: {
		changed: false,
		busy: false,
		values: {} satisfies Partial<UserPermissions>,
		error: null as string | null,
	},
	passwordReset: {
		activated: false,
		busy: false,
		input: '',
		displayPassword: null as  string | null,
		error: null as string | null,
	},
	deleteUser: {
		activated: false,
		busy: false,
		error: null as string | null,
	},
});

onMounted(async () => {
	const { id } = route.params;
	if (typeof id !== "string") {
		state.user.error = "User id not provided";
		return;
	}

	const { data, error } = await client.users.list({ ids: [id] });
	if (!data || error) {
		state.user.error = error?.message || "Unable to load user";
		state.user.ready = true;
		return;
	} else if (!data.entries.length) {
		state.user.error = "User not found";
		state.user.ready = true;
		return;
	}

	state.user.entry = data.entries[0];
	state.user.ready = true;
	state.permissions.values = { ...state.user.entry.permissions };
});

const updatePermissions = async () => {
	state.permissions.busy = true;

	const { data, error } = await client.users.setPermissions(
		state.user.entry!.id,
		{ permissions: state.permissions.values },
	);

	if (!data || error) {
		state.permissions.error = error?.message || "Unable up update user permissions";
		state.permissions.busy = false;
		return;
	}

	state.user.entry = data;
	state.permissions.values = { ...data.permissions };
	state.permissions.changed = false;
	state.permissions.busy = false;
};

const startPasswordReset = () => {
	resetPasswordResetter();
	state.passwordReset.activated = true;
};

const resetPasswordResetter = () => {
	state.passwordReset.activated = false;
	state.passwordReset.busy = false;
	state.passwordReset.error = null;
	state.passwordReset.input = '';
	state.passwordReset.displayPassword = null;
};

const resetPassword = async () => {

	const password = state.passwordReset.input;

	state.passwordReset.busy = true;

	const { data, error } = await client.users.resetPassword(state.user.entry!.id, { password });
	if (!data || error) {
		state.passwordReset.error = error?.message || "Unable up update user permissions";
		state.passwordReset.busy = false;
		return;
	}

	state.passwordReset.displayPassword = data.credentials?.password || password;

	state.passwordReset.busy = false;
};

const startUserDeletion = () => {

	resetUserDeletion();

	state.deleteUser.busy = true;

	setTimeout(() => {
		state.deleteUser.busy = false;
		state.deleteUser.activated = true;
	}, 1500);
};

const resetUserDeletion = () => {
	state.deleteUser.activated = false;
	state.deleteUser.busy = false;
	state.deleteUser.error = null;
};

const deleteUser = async () => {

	state.deleteUser.busy = true;

	const { error } = await client.users.remove(state.user.entry!.id);
	if (error) {
		state.deleteUser.error = error.message || 'Unable to delet user';
		state.deleteUser.busy = false;
		return;
	}

	router.push(backHref);
};

const backHref = '/dashboard/manage/users';

</script>

<template>
	<AppUiHeader :backHref="backHref">
		<template v-slot:title>
			{{
				intl(lang, {
					en: "Manage user",
					de: "Nutzer verwalten",
					uk: "Керування користувачем",
				})
			}}
		</template>
	</AppUiHeader>

	<InlineErrorMessage v-if="state.user.error">
		<template v-slot:title> Failed to load user data </template>
		{{ state.user.error }}
	</InlineErrorMessage>

	<LoadingMessage v-else-if="!state.user.ready">
		{{
			intl(lang, {
				en: "Loading user...",
				uk: "Завантажуємо користувача...",
				de: "Nutzer laden...",
			})
		}}
	</LoadingMessage>

	<template v-else>
		<div class="user-management">
			<div class="user-header">
				<div class="name">
					{{ state.user.entry!.username }}
				</div>
				<div class="created">
					Created: {{ fmtDateString(state.user.entry!.created) }}
				</div>
			</div>

			<div class="settings-section">
				<div class="label">Update permissions</div>

				<UserPermissionsSet
					v-model="state.permissions.values"
					@click="state.permissions.changed = true"
				/>

				<InlineErrorMessage v-if="state.permissions.error">
					<template v-slot:title>
						Failed to update user permissions
					</template>
					{{ state.permissions.error }}
				</InlineErrorMessage>

				<GenericButton
					variant="thin"
					:disabled="!state.permissions.changed || state.permissions.busy"
					:spinner="state.permissions.busy"
					@click="updatePermissions">
					Update →
				</GenericButton>
			</div>

			<div class="settings-section">

				<div class="label">Reset password</div>

				<template v-if="state.passwordReset.activated">

					<template v-if="state.passwordReset.displayPassword">

						<div class="new-password-banner">
							<div class="title">
								New password:
							</div>
							<div class="password">
								{{ state.passwordReset.displayPassword }}
							</div>
						</div>

						<InputRow>

							<GenericButton variant="thin" :disabled="state.passwordReset.busy" @click="resetPasswordResetter">
								Done
							</GenericButton>
						</InputRow>

					</template>

					<template v-else>

						<GenericInput placeholder="(leave empty to autogenerate)" v-model="state.passwordReset.input" />

						<InputRow>

							<GenericButton variant="thin" theme="orange" :disabled="state.passwordReset.busy" :spinner="state.passwordReset.busy" @click="resetPassword">
								Reset password →
							</GenericButton>

							<GenericButton variant="thin" :disabled="state.passwordReset.busy" @click="resetPasswordResetter">
								Cancel
							</GenericButton>
						</InputRow>

					</template>

					<InlineErrorMessage v-if="state.passwordReset.error">
						<template v-slot:title>
							Failed to reset password
						</template>
						{{ state.passwordReset.error }}
					</InlineErrorMessage>

				</template>

				<GenericButton v-else variant="thin" theme="orange" @click="startPasswordReset">
					Start password reset
				</GenericButton>
			</div>

			<div class="settings-section">
				<div class="label">Delete user record and data</div>

				<InlineErrorMessage v-if="state.deleteUser.error">
					<template v-slot:title>
						Failed to delete user
					</template>
					{{ state.deleteUser.error }}
				</InlineErrorMessage>

				<InputRow v-else-if="state.deleteUser.activated">

					<GenericButton variant="thin" theme="red" :disabled="state.deleteUser.busy" :spinner="state.deleteUser.busy" @click="deleteUser">
						Yes, delete user and their data →
					</GenericButton>

					<GenericButton variant="thin" :disabled="state.deleteUser.busy" @click="resetUserDeletion">
						Cancel
					</GenericButton>
				</InputRow>

				<GenericButton v-else variant="thin" theme="red" :disabled="state.deleteUser.busy" :spinner="state.deleteUser.busy" @click="startUserDeletion">
					Delete user
				</GenericButton>
			</div>
		</div>
	</template>
</template>

<style lang="scss" scoped>
.user-header {
	display: flex;
	flex-direction: column;
	gap: 0.5rem;

	.name {
		font-size: 2rem;
	}
	.created {
		font-size: 0.75rem;
	}
}

.user-management {
	display: flex;
	flex-direction: column;
	gap: 2rem;

	.settings-section {
		display: flex;
		flex-direction: column;
		gap: 1rem;

		& > .label {
			font-size: 1.25rem;
		}
	}
}

.new-password-banner {
	border: 1px solid var(--app-theme-powder-trail);
	border-radius: 0.5rem;

	.title {
		padding: 0.25rem 0.5rem;
		font-size: 0.75rem;
		background-color: var(--app-theme-ghostly-glow);
	}

	.password {
		padding: 0.5rem;
		font-size: 0.85rem;
		font-weight: bold;
		max-width: 100%;
		overflow: hidden;
		word-break: break-all;
	}
}

</style>
