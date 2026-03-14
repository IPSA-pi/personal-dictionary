<script lang="ts">
	import { ChevronRight, Home } from 'lucide-svelte';
	import type { LayoutData } from './$types';

	let { data, children }: { data: LayoutData; children: import('svelte').Snippet } = $props();
</script>

<div>
	<!-- Breadcrumb nav -->
	<nav class="border-b border-slate-800 px-4 py-3">
		<div class="mx-auto flex max-w-3xl items-center gap-1.5 text-sm text-slate-500">
			<a href="/" class="flex items-center gap-1 transition-colors hover:text-slate-300">
				<Home class="h-3.5 w-3.5" />
				Collections
			</a>
			<ChevronRight class="h-3.5 w-3.5" />
			<span class="text-slate-300">
				{data.collection.icon}
				{data.collection.name}
			</span>
		</div>
	</nav>

	{@render children()}
</div>
