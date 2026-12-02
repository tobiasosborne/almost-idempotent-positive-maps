<script lang="ts">
	/** The slug line: the commit the page was built from, the date and commit of the recorded Lean check, its axioms. */
	import slug from '../slug.json';
	const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
	const [y, m, d] = slug.checked.split('-').map(Number);
	const date = `${d} ${MONTHS[m - 1]} ${y}`;
</script>

<div class="slug"><span>built from {slug.commit} · Lean check recorded {date}, {slug.checkedAt} · {slug.axioms.join(', ')}</span></div>
