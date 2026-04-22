import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DButton from "discourse/components/d-button";
import { not } from "discourse/truth-helpers";
import { i18n } from "discourse-i18n";

export default class QotdEntryEdit extends Component {
  // Form-draft local state. Entry is passed in once when the editor mounts
  // (inside {{#if @expanded}}); editing arg-changes is not applicable here.
  /* eslint-disable ember/no-tracked-properties-from-args */
  @tracked question = this.args.entry.question;
  @tracked hint = this.args.entry.hint;
  @tracked scheduledOn = this.args.entry.scheduled_on;
  /* eslint-enable ember/no-tracked-properties-from-args */
  @tracked saving = false;
  @tracked saved = false;

  @action
  updateQuestion(e) {
    this.question = e.target.value;
    this.saved = false;
  }

  @action
  updateHint(e) {
    this.hint = e.target.value;
    this.saved = false;
  }

  @action
  updateDate(e) {
    this.scheduledOn = e.target.value;
    this.saved = false;
  }

  @action
  async save() {
    this.saving = true;
    this.saved = false;
    try {
      await this.args.onSave?.({
        question: this.question,
        hint: this.hint,
        scheduled_on: this.scheduledOn,
      });
      this.saved = true;
    } finally {
      this.saving = false;
    }
  }

  get canSave() {
    return !this.saving && (this.question ?? "").trim().length > 0;
  }

  <template>
    <div class="qotd-edit">
      <label>{{i18n "qotd.columns.date"}}</label>
      <input
        type="date"
        value={{this.scheduledOn}}
        {{on "change" this.updateDate}}
      />

      <label>Question</label>
      <textarea
        rows="6"
        value={{this.question}}
        {{on "input" this.updateQuestion}}
      />

      <label>Hint</label>
      <textarea rows="3" value={{this.hint}} {{on "input" this.updateHint}} />

      <div class="qotd-edit-actions">
        <DButton
          @action={{this.save}}
          @label="qotd.save"
          @icon="check"
          @disabled={{not this.canSave}}
          class="btn-primary"
        />
        {{#if this.saved}}<span class="qotd-saved">Saved</span>{{/if}}
        <DButton @action={{@onFireNow}} @label="qotd.fire_now" @icon="bolt" />
        <DButton
          @action={{@onDelete}}
          @label="qotd.delete"
          @icon="trash-can"
          class="btn-danger"
        />
      </div>
    </div>
  </template>
}
