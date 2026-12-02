<script lang="ts">
	/** The slug line: branch and commit, the axioms of the Lean check, the date of the check. */
	import slug from '../slug.json';
	const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
	const [y, m, d] = slug.checked.split('-').map(Number);
	const date = `${d} ${MONTHS[m - 1]} ${y}`;
</script>

<div class="slug"><span>{slug.branch} {slug.commit} · {slug.axioms.join(', ')} · {date}</span></div>
