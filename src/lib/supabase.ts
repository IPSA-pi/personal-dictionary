import { createClient } from '@supabase/supabase-js';
import { PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY } from '$env/static/public';

export const supabase = createClient(PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY);

export interface Collection {
	id: string;
	user_id: string;
	name: string;
	slug: string;
	description: string | null;
	icon: string;
	created_at: string;
}

export interface Word {
	id: string;
	user_id: string;
	dictionary_id: string;
	term: string;
	definition: string;
	example: string | null;
	tags: string[];
	// SRS Tracking
	repetition_count: number;
	ease_factor: number;
	interval: number;
	next_review_at: string;
	last_reviewed: string | null;
	created_at: string;
}

export function slugify(name: string): string {
	return name
		.toLowerCase()
		.trim()
		.replace(/[^a-z0-9]+/g, '-')
		.replace(/^-|-$/g, '');
}
