<template>
	<article class="gl-plugin" aria-label="NETWORK">
		<!-- aria-label: once loaded the title is a <th>, not a heading. Keep this
		comment INSIDE the root: the build keeps template comments, and one
		before <article> would make a second root node and drop data-plugin. -->
		<div v-if="error || !payload" class="gl-plugin-title">
			<h2 class="gl-header">NETWORK</h2>
		</div>
		<p v-if="error" class="gl-level-critical">{{ error }}</p>
		<p v-else-if="!payload" class="gl-muted">loading…</p>
		<table v-else class="gl-table">
			<thead>
				<!-- G9-6 D6: the TUI's header row -- the block title, then the rate
				labels from the schema. An empty collection keeps this row and
				shows no line, as the TUI paints its header. -->
				<tr>
					<th class="gl-header">NETWORK</th>
					<th v-for="field in RATE_FIELDS" :key="field" class="gl-header gl-num">
						{{ labelFor(labels, field) }}
					</th>
				</tr>
			</thead>
			<tbody>
				<!-- The row key hardcodes `interface_name` on purpose: deriving it
				from `payload._key` yields `item[undefined]` against a server that
				does not publish `_key`, i.e. one duplicate key per row. -->
				<tr v-for="item in rows" :key="item.interface_name">
					<td>
						<span class="gl-name gl-truncate gl-truncate-start" :title="nameOf(item)"><bdi>{{ nameOf(item) }}</bdi></span>
					</td>
					<!-- The tier goes on the <span>, not the <td>: a prominent badge's
					background would otherwise fill the whole cell. -->
					<td v-for="field in RATE_FIELDS" :key="field" class="gl-num">
						<span :class="cellClassFor(payload, item, field)">{{
							formatNetworkRate(item[field], !!serverArgs.byte)
						}}</span>
					</td>
				</tr>
			</tbody>
		</table>
	</article>
</template>

<script>
import { formatNetworkRate } from "./format.js";
import { labelFor } from "./labels.js";
import { cellClassFor } from "./columns.js";
import { displayName } from "./rows.js";

const RATE_FIELDS = ["bytes_recv", "bytes_sent"];

export default {
	name: "PluginNetwork",
	props: {
		payload: { type: Object, default: null },
		error: { type: String, default: undefined },
		labels: { type: Object, default: () => ({}) },
		// `byte` (--byte) switches the rates from bits to bytes, as in the TUI.
		serverArgs: { type: Object, default: () => ({}) },
		// Declared but unused: this component is hidden as a whole rather than
		// shrunk (spec D7). An undeclared prop becomes a fallthrough attribute.
		degrade: { type: Object, default: () => ({}) },
	},
	computed: {
		// A computed, not data(): data() would hand the template a deeply
		// reactive Proxy of the array.
		RATE_FIELDS: () => RATE_FIELDS,
		// Mirrors network/render_curses_v5.py:129-142: skip a down interface
		// (v4 #765), one hide_zero still hides, and one with no rate yet (cycle
		// 1). Payload order -- the TUI does not sort this block.
		rows() {
			return (this.payload?.data || []).filter(
				(item) =>
					item.is_up !== false && item.hidden !== true && item.bytes_recv != null && item.bytes_sent != null,
			);
		},
	},
	methods: {
		labelFor,
		cellClassFor,
		formatNetworkRate,
		nameOf(item) {
			return displayName(item, "interface_name");
		},
	},
};
</script>

<style scoped>
/* G9-6 D3: the TUI's name width (network/render_curses_v5.py _NAME_MAX_WIDTH). */
.gl-plugin {
	--gl-name-width: 18ch;
}
</style>
