<script lang="ts">
	import { Search, Tag, Clock, Plus, Trash2, X, BookOpen } from 'lucide-svelte';
	import { supabase } from '$lib/supabase';
	import type { Word } from '$lib/supabase';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();

	// --- Demo seed words (shown when not authenticated) ---
	const SEED_WORDS: Word[] = [
		{
			id: '1',
			user_id: 'demo',
			dictionary_id: 'demo-general-english',
			term: 'Ephemeral',
			definition: 'Lasting for a very short time; transitory.',
			example: 'The ephemeral beauty of cherry blossoms makes them all the more precious.',
			tags: ['adjective', 'time'],
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString(),
			last_reviewed: null,
			created_at: new Date().toISOString()
		},
		{
			id: '2',
			user_id: 'demo',
			dictionary_id: 'demo-general-english',
			term: 'Sonder',
			definition: 'The realization that each passerby has a life as vivid and complex as your own.',
			example: 'Standing in a busy train station, she was struck by a deep sense of sonder.',
			tags: ['noun', 'philosophy'],
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString(),
			last_reviewed: null,
			created_at: new Date().toISOString()
		},
		{
			id: '3',
			user_id: 'demo',
			dictionary_id: 'demo-general-english',
			term: 'Petrichor',
			definition: 'The pleasant, earthy smell produced when rain falls on dry soil.',
			example: 'After weeks of drought, the petrichor was overwhelming and welcome.',
			tags: ['noun', 'nature'],
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString(),
			last_reviewed: null,
			created_at: new Date().toISOString()
		},
		{
			id: '4',
			user_id: 'demo',
			dictionary_id: 'demo-general-english',
			term: 'Laconic',
			definition: 'Using very few words; brief and concise.',
			example: 'His laconic reply — "No." — ended the debate.',
			tags: ['adjective', 'language'],
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString(),
			last_reviewed: null,
			created_at: new Date().toISOString()
		},
		{
			id: '5',
			user_id: 'demo',
			dictionary_id: 'demo-general-english',
			term: 'Serendipity',
			definition: 'The occurrence of events by chance in a happy or beneficial way.',
			example: 'Finding that rare book at a garage sale was pure serendipity.',
			tags: ['noun'],
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString(),
			last_reviewed: null,
			created_at: new Date().toISOString()
		}
	];

	// --- State ---
	let words = $state<Word[]>(SEED_WORDS);
	let query = $state('');

	const UUID_RE = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
	const isDemo = $derived(!UUID_RE.test(data.collection.id));

	// Load real words from Supabase when authenticated
	$effect(() => {
		if (isDemo) return;
		supabase
			.from('words')
			.select('*')
			.eq('dictionary_id', data.collection.id)
			.order('created_at', { ascending: false })
			.then(({ data: w }) => {
				if (w && w.length > 0) words = w;
			});
	});

	const STUDY_THRESHOLD = 20;
	let isStudyLocked = $derived(words.length < STUDY_THRESHOLD);

	let filtered = $derived.by(() => {
		const q = query.trim().toLowerCase();
		if (!q) return words;
		return words.filter(
			(w) =>
				w.term.toLowerCase().includes(q) ||
				w.definition.toLowerCase().includes(q) ||
				w.tags.some((t) => t.toLowerCase().includes(q))
		);
	});

	function formatDate(iso: string | null): string {
		if (!iso) return 'Never';
		return new Date(iso).toLocaleDateString(undefined, { month: 'short', day: 'numeric' });
	}

	async function deleteWord(id: string) {
		if (!confirm('Delete this word?')) return;

		const original = [...words];
		words = words.filter((w) => w.id !== id);

		if (isDemo) return;

		const { error } = await supabase.from('words').delete().eq('id', id);

		if (error) {
			console.error('Delete failed:', error);
			words = original;
		}
	}

	// --- Add Word modal ---
	let showAddModal = $state(false);
	let newWord = $state({ term: '', definition: '', example: '', tags: [] as string[] });
	let tagInput = $state('');

	let availableTags = $derived([...new Set(words.flatMap((w) => w.tags))]);

	async function addWord() {
		if (!newWord.term || !newWord.definition) return;

		const wordToInsert = {
			term: newWord.term.trim(),
			definition: newWord.definition.trim(),
			example: newWord.example.trim() || null,
			tags: newWord.tags,
			user_id: 'demo',
			dictionary_id: data.collection.id,
			repetition_count: 0,
			ease_factor: 2.5,
			interval: 0,
			next_review_at: new Date().toISOString()
		};

		const tempId = crypto.randomUUID();
		const optimistic: Word = {
			...wordToInsert,
			id: tempId,
			last_reviewed: null,
			created_at: new Date().toISOString()
		};

		words = [optimistic, ...words];
		showAddModal = false;
		newWord = { term: '', definition: '', example: '', tags: [] };
		tagInput = '';

		if (isDemo) return;

		const { data: saved, error } = await supabase
			.from('words')
			.insert([wordToInsert])
			.select()
			.single();

		if (error) {
			console.error('Insert failed:', error);
			words = words.filter((w) => w.id !== tempId);
		} else if (saved) {
			words = words.map((w) => (w.id === tempId ? saved : w));
		}
	}
</script>

<svelte:head>
	<title>{data.collection.name} — Personal Dictionary</title>
</svelte:head>

<main class="mx-auto max-w-3xl px-4 py-10">
	<!-- Header -->
	<header class="mb-8 flex items-center justify-between gap-3">
		<div class="flex items-center gap-3">
			<span class="text-3xl">{data.collection.icon}</span>
			<div>
				<h1 class="text-xl font-semibold text-slate-100">{data.collection.name}</h1>
				{#if data.collection.description}
					<p class="text-sm text-slate-500">{data.collection.description}</p>
				{/if}
			</div>
		</div>

		<div class="flex items-center gap-2">
			<button
				onclick={() => (showAddModal = true)}
				class="flex items-center gap-2 rounded-lg border border-slate-700 bg-slate-800 px-4 py-2
				       text-sm font-medium text-slate-200 transition-colors hover:bg-slate-700"
			>
				<Plus class="h-4 w-4" />
				Add Word
			</button>

			{#if isStudyLocked}
				<div class="group relative">
					<span
						class="flex cursor-not-allowed items-center gap-2 rounded-lg border border-slate-700
						       bg-slate-800 px-4 py-2 text-sm font-medium text-slate-500"
					>
						<BookOpen class="h-4 w-4" />
						Study
					</span>
					<div
						class="pointer-events-none absolute bottom-full right-0 mb-2 w-52 rounded-lg border
						       border-slate-700 bg-slate-900 px-3 py-2 text-xs text-slate-300 opacity-0
						       shadow-xl transition-opacity group-hover:opacity-100"
					>
						Add {STUDY_THRESHOLD - words.length} more words to unlock Study Mode.
					</div>
				</div>
			{:else}
				<a
					href="/{data.collection.slug}/study"
					class="flex items-center gap-2 rounded-lg bg-indigo-600 px-4 py-2 text-sm font-medium
					       text-white shadow-lg shadow-indigo-900/20 transition-colors hover:bg-indigo-500"
				>
					<BookOpen class="h-4 w-4" />
					Study
				</a>
			{/if}
		</div>
	</header>

	<!-- Search -->
	<div class="relative mb-6">
		<Search
			class="pointer-events-none absolute left-3 top-1/2 h-4 w-4 -translate-y-1/2 text-slate-400"
		/>
		<input
			type="search"
			bind:value={query}
			placeholder="Search terms, definitions, or tags…"
			class="w-full rounded-lg border border-slate-700 bg-slate-800 py-3 pl-10 pr-4 text-slate-100
			       placeholder:text-slate-500 transition-colors focus:border-indigo-500 focus:outline-none
			       focus:ring-1 focus:ring-indigo-500"
		/>
	</div>

	<p class="mb-4 text-sm text-slate-500">
		{filtered.length} of {words.length} word{words.length === 1 ? '' : 's'}
	</p>

	<!-- Word list -->
	{#if filtered.length === 0}
		<div class="rounded-lg border border-slate-700 bg-slate-800 px-6 py-12 text-center">
			{#if query}
				<p class="text-slate-400">
					No words match <span class="text-slate-200">"{query}"</span>.
				</p>
			{:else}
				<p class="mb-1 text-slate-300">No words yet.</p>
				<p class="text-sm text-slate-500">Add your first word to this collection.</p>
			{/if}
		</div>
	{:else}
		<ul class="space-y-3">
			{#each filtered as word (word.id)}
				<li
					class="group rounded-lg border border-slate-700 bg-slate-800 px-5 py-4 transition-colors
					       hover:border-slate-600"
				>
					<div class="mb-1 flex items-start justify-between gap-4">
						<h2 class="text-lg font-medium text-slate-100">{word.term}</h2>
						<div class="flex items-center gap-3">
							<span class="flex shrink-0 items-center gap-1 text-xs text-slate-500">
								<Clock class="h-3 w-3" />
								{formatDate(word.last_reviewed)}
							</span>
							<button
								onclick={() => deleteWord(word.id)}
								class="text-slate-600 opacity-0 transition-all hover:text-red-400
								       group-hover:opacity-100"
								title="Delete word"
							>
								<Trash2 class="h-4 w-4" />
							</button>
						</div>
					</div>

					<p class="mb-3 text-sm leading-relaxed text-slate-300">{word.definition}</p>

					{#if word.example}
						<p class="mb-3 border-l-2 border-slate-600 pl-3 text-sm italic text-slate-400">
							{word.example}
						</p>
					{/if}

					{#if word.tags.length > 0}
						<div class="flex flex-wrap gap-1.5">
							{#each word.tags as tag}
								<span
									class="flex items-center gap-1 rounded-full bg-slate-700 px-2.5 py-0.5 text-xs
									       text-slate-300"
								>
									<Tag class="h-2.5 w-2.5" />
									{tag}
								</span>
							{/each}
						</div>
					{/if}
				</li>
			{/each}
		</ul>
	{/if}
</main>

<!-- Add Word Modal -->
{#if showAddModal}
	<div
		class="fixed inset-0 z-50 flex items-center justify-center bg-slate-950/80 p-4 backdrop-blur-sm"
	>
		<div class="w-full max-w-md rounded-xl border border-slate-700 bg-slate-900 p-6 shadow-2xl">
			<div class="mb-6 flex items-center justify-between">
				<h2 class="text-xl font-semibold text-slate-100">Add New Word</h2>
				<button
					onclick={() => (showAddModal = false)}
					class="text-slate-400 transition-colors hover:text-white"
				>
					<X class="h-5 w-5" />
				</button>
			</div>

			<div class="space-y-4">
				<div>
					<label
						for="term"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Word / Term
					</label>
					<input
						id="term"
						type="text"
						bind:value={newWord.term}
						placeholder="e.g. Ephemeral"
						class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
						       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
						       focus:ring-indigo-500 transition-colors"
					/>
				</div>

				<div>
					<label
						for="definition"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Definition
					</label>
					<textarea
						id="definition"
						bind:value={newWord.definition}
						placeholder="Enter the meaning..."
						rows="3"
						class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
						       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
						       focus:ring-indigo-500 transition-colors"
					></textarea>
				</div>

				<div>
					<label
						for="example"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Example Sentence (optional)
					</label>
					<input
						id="example"
						type="text"
						bind:value={newWord.example}
						placeholder="How is it used?"
						class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
						       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
						       focus:ring-indigo-500 transition-colors"
					/>
				</div>

				<div>
					<label
						for="tags"
						class="mb-1.5 block text-xs font-medium uppercase tracking-wider text-slate-400"
					>
						Tags
					</label>
					<div class="mb-2 flex flex-wrap gap-2">
						{#each newWord.tags as tag}
							<span
								class="flex items-center gap-1 rounded-full border border-indigo-500/20
								       bg-indigo-500/10 px-2.5 py-1 text-xs text-indigo-300"
							>
								{tag}
								<button
									onclick={() => (newWord.tags = newWord.tags.filter((t) => t !== tag))}
									class="hover:text-white"
								>×</button>
							</span>
						{/each}
					</div>
					<div class="relative">
						<input
							type="text"
							bind:value={tagInput}
							placeholder="Add tag and press Enter…"
							onkeydown={(e) => {
								if (e.key === 'Enter' && tagInput.trim()) {
									e.preventDefault();
									if (!newWord.tags.includes(tagInput.trim())) {
										newWord.tags = [...newWord.tags, tagInput.trim()];
									}
									tagInput = '';
								}
							}}
							class="w-full rounded-lg border border-slate-700 bg-slate-800 px-4 py-2.5 text-slate-100
							       placeholder:text-slate-500 focus:border-indigo-500 focus:outline-none focus:ring-1
							       focus:ring-indigo-500 transition-colors"
						/>
						{#if tagInput && availableTags.filter((t) => t.toLowerCase().includes(tagInput.toLowerCase()) && !newWord.tags.includes(t)).length > 0}
							<div
								class="absolute z-10 mt-1 max-h-32 w-full overflow-y-auto rounded-lg border
								       border-slate-700 bg-slate-800 shadow-xl"
							>
								{#each availableTags.filter((t) => t.toLowerCase().includes(tagInput.toLowerCase()) && !newWord.tags.includes(t)) as suggestion}
									<button
										class="w-full px-4 py-2 text-left text-sm text-slate-300 transition-colors
										       hover:bg-slate-700 hover:text-white"
										onclick={() => {
											newWord.tags = [...newWord.tags, suggestion];
											tagInput = '';
										}}
									>
										{suggestion}
									</button>
								{/each}
							</div>
						{/if}
					</div>
				</div>
			</div>

			<div class="mt-8 flex gap-3">
				<button
					onclick={() => {
						showAddModal = false;
						newWord = { term: '', definition: '', example: '', tags: [] };
						tagInput = '';
					}}
					class="flex-1 rounded-lg border border-slate-700 px-4 py-2.5 text-sm font-medium
					       text-slate-300 transition-colors hover:bg-slate-800"
				>
					Cancel
				</button>
				<button
					onclick={addWord}
					disabled={!newWord.term || !newWord.definition}
					class="flex-1 rounded-lg bg-indigo-600 px-4 py-2.5 text-sm font-medium text-white
					       shadow-lg shadow-indigo-900/20 transition-colors hover:bg-indigo-500
					       disabled:cursor-not-allowed disabled:opacity-50"
				>
					Save Word
				</button>
			</div>
		</div>
	</div>
{/if}
