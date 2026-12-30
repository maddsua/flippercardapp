<template>
	<div class="users-list">
		<slot>
			[Users]
		</slot>
	</div>
</template>

<style lang="scss" scoped>
	.users-list {
		display: flex;
		flex-direction: column;
		gap: 0.5rem;
	}
</style>
