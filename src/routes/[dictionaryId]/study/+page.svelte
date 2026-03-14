<script lang="ts">
	import { BookOpen } from 'lucide-svelte';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();
</script>

<svelte:head>
	<title>Study — {data.collection.name}</title>
</svelte:head>

<main class="mx-auto max-w-xl px-4 py-16 text-center">
	<BookOpen class="mx-auto mb-4 h-12 w-12 text-indigo-400 opacity-60" />
	<h1 class="mb-2 text-2xl font-semibold text-slate-100">Study Mode</h1>
	<p class="mb-1 text-slate-400">
		Collection: <span class="text-slate-200">{data.collection.icon} {data.collection.name}</span>
	</p>
	<p class="text-sm text-slate-500">
		Spaced-repetition flashcards — coming soon.
	</p>
	<a
		href="/{data.collection.slug}"
		class="mt-8 inline-block rounded-lg border border-slate-700 px-5 py-2.5 text-sm text-slate-300
		       transition-colors hover:bg-slate-800"
	>
		← Back to word list
	</a>
</main>
