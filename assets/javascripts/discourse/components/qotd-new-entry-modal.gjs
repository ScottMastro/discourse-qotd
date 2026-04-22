import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DButton from "discourse/components/d-button";
import DModal from "discourse/components/d-modal";
import { not } from "discourse/truth-helpers";

export default class QotdNewEntryModal extends Component {
  @tracked question = this.args.model?.preset?.question ?? "";
  @tracked hint = this.args.model?.preset?.hint ?? "";
  @tracked saving = false;

  @action
  updateQuestion(e) {
    this.question = e.target.value;
  }

  @action
  updateHint(e) {
    this.hint = e.target.value;
  }

  get canSave() {
    return !this.saving && this.question.trim().length > 0;
  }

  @action
  async save() {
    this.saving = true;
    try {
      await this.args.model.onSave({
        question: this.question,
        hint: this.hint,
      });
      this.args.closeModal?.();
    } finally {
      this.saving = false;
    }
  }

  <template>
    <DModal @title="New QOTD entry" @closeModal={{@closeModal}}>
      <:body>
        <div class="qotd-new-entry">
          <label>
            Question
            <textarea
              rows="5"
              value={{this.question}}
              {{on "input" this.updateQuestion}}
            />
          </label>

          <label>
            Hint
            <textarea
              rows="3"
              value={{this.hint}}
              {{on "input" this.updateHint}}
            />
          </label>
        </div>
      </:body>
      <:footer>
        <DButton
          @action={{this.save}}
          @label="qotd.save"
          @icon="check"
          @disabled={{not this.canSave}}
          class="btn-primary"
        />
        <DButton @action={{@closeModal}} @label="cancel" />
      </:footer>
    </DModal>
  </template>
}
