<script lang="ts" setup>
import type { User } from '@/api_models';
import { fmtDateString } from '@/date';
import { computed } from 'vue';

const props = defineProps<{
	entry: User;
}>();

const permissions = computed(() => Array.from(Object.entries(props.entry.permissions || {})).filter(([_, set]) => set).map(([key]) => key));

</script>

<template>
	<div class="user-list-entry">
		<div class="user-profile"></div>
		<div class="user-details">
			<div class="user-name">
				{{ props.entry.username }}
			</div>
			<div class="user-created">
				Created: {{ fmtDateString(props.entry.created) }}
			</div>
			<div class="user-permissions">
				<span v-for="item of permissions">
					{{ item }}
				</span>
			</div>
		</div>
	</div>
</template>

<style lang="scss" scoped>
	.user-list-entry {
		display: flex;
		flex-direction: row;
		align-items: start;
		gap: 1rem;
		padding: 1rem;
		border-radius: 0.75rem;
		background-color: var(--app-theme-ghostly-glow);

		.user-profile {
			width: 2rem;
			height: 2rem;
			background-size: contain;
			background-position: center;
			background-repeat: no-repeat;
			background-image: url(/src/assets/icons/user-icon-mask.svg);
		}

		.user-details {
			display: flex;
			flex-direction: column;
			gap: 0.5rem;

			.user-name {
				line-height: 1rem;
				max-width: 100%;
				overflow: hidden;
				text-overflow: ellipsis;
				white-space: nowrap;
			}

			.user-created {
				font-size: 0.55rem;
				color: var(--app-theme-mysterious-white);
			}
		}

		.user-permissions {
			display: flex;
			flex-flow: row wrap;
			gap: 0.25rem;

			span {
				display: block;
				padding: 0.125rem 0.25rem;
				border-radius: 0.5rem;
				font-size: 0.5rem;
				font-weight: 600;
				color: var(--app-theme-snow-white);
				background-color: var(--app-theme-rich-mint);
			}
		}

		&:hover {
			cursor: pointer;
			background-color: var(--app-theme-powder-trail);
		}
	}
</style>
