import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import DModal from "discourse/components/d-modal";
import { ajax } from "discourse/lib/ajax";
import { extractError } from "discourse/lib/ajax-error";
import { i18n } from "discourse-i18n";

export default class QotdAiSuggestModal extends Component {
  @tracked loading = true;
  @tracked error = null;
  @tracked text = "";

  constructor() {
    super(...arguments);
    this.fetch();
  }

  async fetch() {
    this.loading = true;
    this.error = null;
    try {
      const res = await ajax("/qotd/suggest", { type: "POST" });
      this.text = res.text ?? "";
    } catch (e) {
      this.error = extractError(e);
    } finally {
      this.loading = false;
    }
  }

  <template>
    <DModal
      @title={{i18n "qotd.ai.modal_title"}}
      @closeModal={{@closeModal}}
      class="qotd-ai-modal"
    >
      <:body>
        {{#if this.loading}}
          <p>{{i18n "qotd.ai.loading"}}</p>
        {{else if this.error}}
          <div class="alert alert-error">{{this.error}}</div>
        {{else}}
          <pre class="qotd-ai-text">{{this.text}}</pre>
        {{/if}}
      </:body>
    </DModal>
  </template>
}
