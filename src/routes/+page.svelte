<script lang="ts">
	import { BookOpen, Plus, X, ChevronRight } from 'lucide-svelte';
	import { supabase, slugify } from '$lib/supabase';
	import type { Collection } from '$lib/supabase';

	// --- Demo seed data ---
	const SEED_COLLECTIONS: Collection[] = [
		{
			id: 'demo-1',
			user_id: 'demo',
			name: 'General English',
			slug: 'general-english',
			description: 'Everyday vocabulary and interesting words',
			icon: '📖',
			created_at: new Date().toISOString()
		}
	];

	let collections = $state<Collection[]>(SEED_COLLECTIONS);

	// Load from Supabase (no-op in demo mode without auth)
	$effect(() => {
		supabase
			.from('dictionaries')
			.select('*')
			.order('created_at')
			.then(({ data }) => {
				if (data && data.length > 0) collections = data;
			});
	});

	// --- Create collection modal ---
	let showModal = $state(false);
	let form = $state({ name: '', description: '', icon: '📖' });
	let saving = $state(false);

	const ICON_OPTIONS = ['📖', '🌍', '💻', '🔬', '🎨', '📐', '🏛️', '🎵', '🌱', '⚡'];

	function resetForm() {
		form = { name: '', description: '', icon: '📖' };
	}

	async function createCollection() {
		if (!form.name.trim()) return;
		saving = true;

		const slug = slugify(form.name);
		const newCollection: Collection = {
			id: crypto.randomUUID(),
			user_id: 'demo',
			name: form.name.trim(),
			slug,
			description: form.description.trim() || null,
			icon: form.icon,
			created_at: new Date().toISOString()
		};

		// Optimistic update
		collections = [...collections, newCollection];
		showModal = false;
		resetForm();
		saving = false;

		const { data, error } = await supabase
			.from('dictionaries')
			.insert([{ ...newCollection, id: undefined }])
			.select()
			.single();

		if (error) {
			console.error('Failed to save collection:', error);
			// Rollback
			collections = collections.filter((c) => c.id !== newCollection.id);
		} else if (data) {
			collections = collections.map((c) => (c.id === newCollection.id ? data : c));
		}
	}
</script>

<svelte:head>
	<title>Personal Dictionary</title>
</svelte:head>

<main class="mx-auto max-w-4xl px-4 py-12">
	<!-- Header -->
	<header class="mb-10 flex items-center justify-between">
		<div class="flex items-center gap-3">
			<BookOpen class="h-7 w-7 text-indigo-400" />
			<h1 class="text-2xl font-semibold tracking-tight text-slate-100">Personal Dictionary</h1>
		</div>
		<button
			onclick={() => (showModal = true)}
			class="flex items-center gap-2 rounded-lg bg-indigo-600 px-4 py-2 text-sm font-medium
			       text-white transition-colors hover:bg-indigo-500 shadow-lg shadow-indigo-900/20"
		>
			<Plus class="h-4 w-4" />
			New Collection
		</button>
	</header>

	<!-- Collections grid -->
	{#if collections.length === 0}
		<div class="rounded-xl border border-dashed border-slate-700 px-6 py-20 text-center">
			<p class="mb-1 text-slate-300">No collections yet.</p>
			<p class="text-sm text-slate-500">Create one to start building your dictionary.</p>
		</div>
	{:else}
		<ul class="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
			{#each collections as col (col.id)}
				<li>
					<a
						href="/{col.slug}"
						class="group flex h-full flex-col rounded-xl border border-slate-700 bg-slate-800 p-5
						       transition-colors hover:border-indigo-500/60 hover:bg-slate-750"
					>
						<div class="mb-3 flex items-start justify-between">
							<span class="text-3xl">{col.icon}</span>
							<ChevronRight
								class="h-4 w-4 text-slate-600 transition-transform group-hover:translate-x-0.5
								       group-hover:text-indigo-400"
							/>
						</div>
						<h2 class="mb-1 font-medium text-slate-100">{col.name}</h2>
						{#if col.description}
							<p class="text-sm text-slate-400 leading-relaxed">{col.description}</p>
						{/if}
					</a>
				</li>
			{/each}
		</ul>
	{/if}
</main>

<!-- Create Collection Modal -->
{#if showModal}
	<div
		class="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4 backdrop-blur-sm"
	>
		<div class="w-full max-w-md rounded-xl border border-slate-700 bg-slate-900 p-6 shadow-2xl">
			<div class="mb-6 flex items-center justify-between">
				<h2 class="text-xl font-semibold text-slate-100">New Collection</h2>
				<button
					onclick={() => {
						showModal = false;
						resetForm();
					}}
					class="text-slate-400 transition-colors hover:text-white"
				>
					<X class="h-5 w-5" />
				</button>
			</div>

			<div class="space-y-4">
				<div>
					<label
						for="col-name"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Name
					</label>
					<input
						id="col-name"
						type="text"
						bind:value={form.name}
						placeholder="e.g. Spanish, React Hooks, Philosophy"
						class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
						       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
						       focus:ring-indigo-500 transition-colors"
					/>
				</div>

				<div>
					<label
						for="col-desc"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Description (optional)
					</label>
					<input
						id="col-desc"
						type="text"
						bind:value={form.description}
						placeholder="What's this collection for?"
						class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
						       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
						       focus:ring-indigo-500 transition-colors"
					/>
				</div>

				<div>
					<p class="mb-2 text-xs font-medium uppercase tracking-wider text-slate-400">Icon</p>
					<div class="flex flex-wrap gap-2">
						{#each ICON_OPTIONS as icon}
							<button
								onclick={() => (form.icon = icon)}
								class="rounded-lg p-2 text-xl transition-colors {form.icon === icon
									? 'bg-indigo-600 ring-1 ring-indigo-400'
									: 'bg-slate-800 hover:bg-slate-700'}"
							>
								{icon}
							</button>
						{/each}
					</div>
				</div>
			</div>

			<div class="mt-8 flex gap-3">
				<button
					onclick={() => {
						showModal = false;
						resetForm();
					}}
					class="flex-1 rounded-lg border border-slate-700 px-4 py-2.5 text-sm font-medium
					       text-slate-300 transition-colors hover:bg-slate-800"
				>
					Cancel
				</button>
				<button
					onclick={createCollection}
					disabled={saving || !form.name.trim()}
					class="flex-1 rounded-lg bg-indigo-600 px-4 py-2.5 text-sm font-medium text-white
					       transition-colors hover:bg-indigo-500 disabled:cursor-not-allowed
					       disabled:opacity-50 shadow-lg shadow-indigo-900/20"
				>
					Create
				</button>
			</div>
		</div>
	</div>
{/if}
