import { supabase } from '$lib/supabase';
import type { Collection } from '$lib/supabase';
import type { LayoutLoad } from './$types';

export const load: LayoutLoad = async ({ params }) => {
	const { data } = await supabase
		.from('dictionaries')
		.select('*')
		.eq('slug', params.dictionaryId)
		.maybeSingle();

	// Fall back to a demo collection when not authenticated
	const collection: Collection = data ?? {
		id: `demo-${params.dictionaryId}`,
		user_id: 'demo',
		name: params.dictionaryId
			.split('-')
			.map((w) => w[0].toUpperCase() + w.slice(1))
			.join(' '),
		slug: params.dictionaryId,
		description: null,
		icon: '📖',
		created_at: new Date().toISOString()
	};

	return { collection };
};
