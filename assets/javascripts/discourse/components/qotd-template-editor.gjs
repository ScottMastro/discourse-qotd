import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DButton from "discourse/components/d-button";
import { not } from "discourse/truth-helpers";
import { i18n } from "discourse-i18n";

export default class QotdTemplateEditor extends Component {
  @tracked titleDraft = this.args.titleTemplate ?? "";
  @tracked bodyDraft = this.args.template ?? "";
  @tracked saving = false;
  @tracked saved = false;

  @action
  updateTitle(e) {
    this.titleDraft = e.target.value;
    this.saved = false;
  }

  @action
  updateBody(e) {
    this.bodyDraft = e.target.value;
    this.saved = false;
  }

  @action
  async save() {
    this.saving = true;
    this.saved = false;
    try {
      await this.args.onSave?.({
        title_template: this.titleDraft,
        template: this.bodyDraft,
      });
      this.saved = true;
    } finally {
      this.saving = false;
    }
  }

  <template>
    <div class="qotd-template-editor">
      <h3>{{i18n "qotd.template_label"}}</h3>
      <p class="help">
        Placeholders available:
        <code>\{{question}}</code>
        <code>\{{hint}}</code>
      </p>

      <label class="qotd-subtitle">Topic title</label>
      <input
        type="text"
        class="qotd-title-template"
        value={{this.titleDraft}}
        disabled={{not @canEdit}}
        {{on "input" this.updateTitle}}
      />

      <label class="qotd-subtitle">Post body</label>
      <textarea
        class="qotd-template"
        rows="8"
        value={{this.bodyDraft}}
        disabled={{not @canEdit}}
        {{on "input" this.updateBody}}
      />

      {{#if @canEdit}}
        <div class="qotd-save-row">
          <DButton
            @action={{this.save}}
            @label="qotd.save"
            @icon="check"
            @disabled={{this.saving}}
            class="btn-primary"
          />
          {{#if this.saved}}<span class="qotd-saved">Saved</span>{{/if}}
        </div>
      {{/if}}
    </div>
  </template>
}
