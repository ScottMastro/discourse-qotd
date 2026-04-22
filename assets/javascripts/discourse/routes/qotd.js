import { service } from "@ember/service";
import { ajax } from "discourse/lib/ajax";
import DiscourseRoute from "discourse/routes/discourse";

export default class QotdRoute extends DiscourseRoute {
  @service currentUser;
  @service router;

  beforeModel() {
    if (!this.currentUser?.can_access_qotd) {
      this.router.replaceWith("discovery.latest");
    }
  }

  model() {
    return ajax("/qotd/list.json");
  }

  setupController(controller, model) {
    super.setupController(controller, model);
    controller.hydrate(model);
  }
}
