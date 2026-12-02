<script lang="ts">
	/** The sheet header: one hairline, the project name, "proof sheet n of N". */
	let { name, of }: { name: string; of: string } = $props();
</script>

<div class="sheethead"><span>{name}</span><span>{of}</span></div>
