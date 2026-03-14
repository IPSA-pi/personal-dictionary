import { redirect } from '@sveltejs/kit';
import { supabase } from '$lib/supabase';
import type { LayoutLoad } from './$types';

export const load: LayoutLoad = async ({ params }) => {
	const { data: collection } = await supabase
		.from('dictionaries')
		.select('*')
		.eq('slug', params.dictionaryId)
		.maybeSingle();

	if (!collection) redirect(307, '/');

	return { collection };
};
