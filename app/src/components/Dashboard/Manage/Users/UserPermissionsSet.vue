<script setup lang="ts">
import type { UserPermissions } from '@/api_models';
import GenericToggle from '@/components/App/Inputs/GenericToggle.vue';

const model = defineModel<Partial<UserPermissions>>();

const keys: Array<keyof UserPermissions> = ['admin', 'content_editing', 'user_management'];

</script>

<template>
	<div class="user-permissions-set">

		<div class="title">
			Permissions
		</div>

		<div v-if="model" class="attribute-list">
			<GenericToggle v-for="key of keys" v-model="model[key]" :label="key" variant="small" />
		</div>

		<template v-else>
			[Permissions set model not mounted]
		</template>

	</div>
</template>

<style lang="scss" scoped>

.user-permissions-set {
	display: flex;
	flex-direction: column;
	gap: 0.75rem;

	& > .title {
		font-size: 0.75rem;
	}

	.attribute-list {
		display: flex;
		flex-direction: column;
		gap: 0.25rem;
	}
}

</style>
