# Personal Dictionary — Project Conventions

## Stack
- **Framework**: SvelteKit 2 + Svelte 5 (Runes API)
- **Language**: TypeScript (strict)
- **Styling**: Tailwind CSS — minimalist dark theme (base: `slate-900`)
- **Icons**: `lucide-svelte`
- **Backend**: Supabase (auth + Postgres database)

## Svelte 5 Runes
Always use the Runes API — never legacy `$:` reactive statements or `export let` props.

```svelte
<script lang="ts">
  let count = $state(0);
  let doubled = $derived(count * 2);

  function increment() {
    count++;
  }
</script>
```

- State: `$state()`
- Derived: `$derived()` or `$derived.by(() => { ... })`
- Effects: `$effect()`
- Props: `let { propName } = $props()`
- Event handlers: use `onclick={handler}` (not `on:click`)

## Tailwind Theme
- Background: `bg-slate-900`
- Surface/cards: `bg-slate-800`
- Border: `border-slate-700`
- Primary text: `text-slate-100`
- Muted text: `text-slate-400`
- Accent: `text-indigo-400` / `bg-indigo-600`
- Focus rings: `focus:ring-indigo-500`

## File Structure
```
src/
  lib/
    supabase.ts      # Supabase client singleton
    types.ts         # Shared TypeScript interfaces
  routes/
    +page.svelte     # Home — word list + search
    +layout.svelte   # Root layout with Tailwind base
```

## Database
See `schema.sql` for the full Postgres schema. The `words` table columns:
`id`, `user_id`, `term`, `definition`, `example`, `tags`, `last_reviewed`, `created_at`

## Environment Variables
Copy `.env.example` to `.env.local` and fill in your Supabase credentials.
Never commit `.env.local`.
