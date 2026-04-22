import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { hash } from "@ember/helper";
import { on } from "@ember/modifier";
import { action } from "@ember/object";
import DButton from "discourse/components/d-button";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import CategoryChooser from "discourse/select-kit/components/category-chooser";
import TagChooser from "discourse/select-kit/components/tag-chooser";
import { i18n } from "discourse-i18n";

export default class QotdSettings extends Component {
  @tracked postTime = this.args.settings.post_time ?? "";
  @tracked categoryId = this.args.settings.category_id ?? null;
  @tracked tags = this.args.settings.default_tags ?? [];
  @tracked saving = false;
  @tracked saved = false;

  @action
  updateTime(e) {
    this.postTime = e.target.value;
    this.saved = false;
  }

  @action
  updateCategory(value) {
    this.categoryId = value;
    this.saved = false;
  }

  @action
  updateTags(value) {
    this.tags = value;
    this.saved = false;
  }

  @action
  async save() {
    this.saving = true;
    this.saved = false;
    try {
      await ajax("/qotd/settings", {
        type: "PUT",
        data: {
          post_time: this.postTime,
          category_id: this.categoryId,
          default_tags: this.tags,
        },
      });
      this.saved = true;
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.saving = false;
    }
  }

  <template>
    <div class="qotd-settings">
      <h3>Publishing settings</h3>
      <div class="qotd-settings-grid">
        <label>
          Daily post time (UTC)
          <input
            type="time"
            value={{this.postTime}}
            disabled={{if @canEdit null true}}
            {{on "input" this.updateTime}}
          />
        </label>

        <label>
          {{i18n "categories.category"}}
          <CategoryChooser
            @value={{this.categoryId}}
            @onChange={{this.updateCategory}}
            @options={{hash disabled=(if @canEdit false true)}}
          />
        </label>

        <label>
          {{i18n "tagging.tags"}}
          <TagChooser
            @tags={{this.tags}}
            @filterable={{true}}
            @onChange={{this.updateTags}}
            @options={{hash disabled=(if @canEdit false true)}}
          />
        </label>
      </div>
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
