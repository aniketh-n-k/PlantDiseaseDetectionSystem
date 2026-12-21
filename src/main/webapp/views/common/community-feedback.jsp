<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.daoimplementation.SiteReviewDAOImpl" %>
<%@ page import="com.plantdisease.model.SiteReview" %>
<%@ page import="com.plantdisease.model.User" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%!
    private String escFeedback(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    private String renderStars(int rating) {
        int r = Math.max(1, Math.min(5, rating));
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < 5; i++) {
            sb.append(i < r ? "★" : "☆");
        }
        return sb.toString();
    }
%>
<%
    User fbUser = (User) session.getAttribute("currentUser");
    String fbReturnTo = request.getParameter("returnTo");
    if (fbReturnTo == null || fbReturnTo.isEmpty()) {
        fbReturnTo = "/";
    }

    SiteReviewDAOImpl fbReviewDAO = new SiteReviewDAOImpl();
    List<SiteReview> publicReviews = fbReviewDAO.getRecentReviews(8);
    double avgRating = fbReviewDAO.getAverageRating();
    int totalReviews = fbReviewDAO.getTotalReviewCount();
%>

<!-- 1. Disease Medicine Suggestion Bar (Sent Directly to Admin Only) -->
<section id="medicine-suggestion-bar" class="card" style="margin-top: 32px; margin-bottom: 28px; padding: 26px 28px; border-top: 4px solid #0f766e; background: linear-gradient(135deg, #ffffff 0%, #f0fdfa 100%);">
    <div style="display: flex; justify-content: space-between; align-items: flex-start; flex-wrap: wrap; gap: 12px; margin-bottom: 16px;">
        <div>
            <span class="section-kicker" style="background: #ccfbf1; color: #0f766e; margin-bottom: 8px;">
                💊 Disease Medicine Suggestion Bar
            </span>
            <h2 style="font-size: 1.35rem; font-weight: 800; color: var(--text-primary); margin-bottom: 4px;">
                Suggest a Crop Disease Medicine or Field Remedy
            </h2>
            <p style="color: var(--text-secondary); font-size: 0.9rem; max-width: 720px;">
                Share which medicine, fungicide, or organic treatment worked best for your crop disease.
                <strong>Sent directly &amp; privately to the Admin only</strong> to help refine advisory recommendations.
            </p>
        </div>
        <span class="badge-role" style="background: #0f172a; color: #f8fafc; padding: 6px 12px; font-size: 0.78rem;">
            🔒 Visible to Admin Only
        </span>
    </div>

    <% if ("true".equals(request.getParameter("medSuggested"))) { %>
        <div class="alert alert-success" style="margin-bottom: 16px;">
            <span>✅</span>
            <span>Thank you! Your medicine suggestion was sent directly and privately to the Admin.</span>
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("medError"))) { %>
        <div class="alert alert-danger" style="margin-bottom: 16px;">
            <span>⚠️</span>
            <span>Please enter the Disease Name, Suggested Medicine, and your opinion before sending.</span>
        </div>
    <% } %>

    <form action="<%= request.getContextPath() %>/medicine-suggestion" method="post">
        <input type="hidden" name="returnTo" value="<%= escFeedback(fbReturnTo) %>">

        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(210px, 1fr)); gap: 14px; margin-bottom: 14px;">
            <div>
                <label class="form-label" style="font-size: 0.85rem;">Crop / Disease Name *</label>
                <input type="text" name="diseaseName" list="diseaseSuggestionOptions" class="form-control"
                       placeholder="e.g. Rice Blast, Tomato Early Blight" required>
                <datalist id="diseaseSuggestionOptions">
                    <option value="Rice Blast">
                    <option value="Rice Brown Spot">
                    <option value="Rice Bacterial Leaf Blight">
                    <option value="Arecanut Yellow Leaf Disease">
                    <option value="Arecanut Koleroga (Mahali)">
                    <option value="Arecanut Leaf Spot">
                    <option value="Coffee Leaf Rust">
                    <option value="Coffee Brown Eye Spot">
                    <option value="Black Pepper Quick Wilt">
                    <option value="Black Pepper Pollu Disease">
                    <option value="Tomato Early Blight">
                    <option value="Tomato Late Blight">
                    <option value="Potato Late Blight">
                    <option value="Pepper Bell Bacterial Spot">
                    <option value="Corn Common Rust">
                </datalist>
            </div>

            <div>
                <label class="form-label" style="font-size: 0.85rem;">Suggested Medicine / Spray *</label>
                <input type="text" name="medicineName" class="form-control"
                       placeholder="e.g. Tricyclazole 75 WP / Bordeaux 1%" required>
            </div>

            <% if (fbUser == null) { %>
                <div>
                    <label class="form-label" style="font-size: 0.85rem;">Your Name (Optional)</label>
                    <input type="text" name="submitterName" class="form-control"
                           placeholder="Guest Farmer">
                </div>
            <% } %>
        </div>

        <div style="display: flex; gap: 12px; align-items: flex-end; flex-wrap: wrap;">
            <div style="flex: 1; min-width: 240px;">
                <label class="form-label" style="font-size: 0.85rem;">Your Opinion / Field Result *</label>
                <input type="text" name="opinionText" class="form-control"
                       placeholder="Share dosage, effectiveness, or how it helped your plants..." required>
            </div>
            <button type="submit" class="btn btn-primary"
                    style="padding: 11px 22px; font-weight: 700; border: none; border-radius: var(--radius-sm); cursor: pointer; white-space: nowrap;">
                💊 Send to Admin Only &rarr;
            </button>
        </div>
    </form>
</section>

<!-- 2. Website Reviews & Improvement Feedback (Visible on Both User & Admin Pages) -->
<section id="website-reviews" class="card" style="margin-bottom: 32px; padding: 26px 28px;">
    <div style="display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 12px; margin-bottom: 20px;">
        <div>
            <span class="section-kicker" style="background: #fef3c7; color: #b45309; margin-bottom: 8px;">
                ⭐ Farmer &amp; User Website Reviews
            </span>
            <h2 style="font-size: 1.35rem; font-weight: 800; color: var(--text-primary); margin-bottom: 4px;">
                Share Your Review to Help Us Improve
            </h2>
            <p style="color: var(--text-secondary); font-size: 0.9rem;">
                Read real feedback from farmers and post your rating on leaf scanning, voice support, and disease advisories.
            </p>
        </div>

        <div style="background: #fffbeb; border: 1px solid #fde68a; border-radius: 12px; padding: 10px 16px; text-align: right;">
            <div style="font-size: 1.25rem; font-weight: 800; color: #b45309;">
                ★ <%= totalReviews > 0 ? String.format(Locale.US, "%.1f", avgRating) : "New" %> / 5.0
            </div>
            <div style="font-size: 0.8rem; color: #92400e;">
                Based on <%= totalReviews %> review<%= totalReviews == 1 ? "" : "s" %>
            </div>
        </div>
    </div>

    <% if ("true".equals(request.getParameter("reviewed"))) { %>
        <div class="alert alert-success" style="margin-bottom: 16px;">
            <span>⭐</span>
            <span>Thank you! Your website review is now published below.</span>
        </div>
    <% } %>

    <% if ("true".equals(request.getParameter("reviewError"))) { %>
        <div class="alert alert-danger" style="margin-bottom: 16px;">
            <span>⚠️</span>
            <span>Please select a star rating and enter your review feedback.</span>
        </div>
    <% } %>

    <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(290px, 1fr)); gap: 24px; align-items: start;">
        <!-- Review Submission Form -->
        <form action="<%= request.getContextPath() %>/review" method="post"
              style="background: #f8fafc; border: 1px solid var(--border-color); border-radius: 12px; padding: 18px;">
            <input type="hidden" name="returnTo" value="<%= escFeedback(fbReturnTo) %>">

            <h3 style="font-size: 1.05rem; font-weight: 700; margin-bottom: 12px; color: var(--text-primary);">
                ✍️ Write a Website Review
            </h3>

            <% if (fbUser == null) { %>
                <div class="form-group" style="margin-bottom: 12px;">
                    <label class="form-label" style="font-size: 0.84rem;">Your Name (Optional)</label>
                    <input type="text" name="reviewerName" class="form-control" placeholder="Farmer Visitor">
                </div>
            <% } else { %>
                <div style="font-size: 0.84rem; color: var(--text-secondary); margin-bottom: 10px;">
                    Posting as <strong><%= escFeedback(fbUser.getName()) %></strong>
                </div>
            <% } %>

            <div class="form-group" style="margin-bottom: 12px;">
                <label class="form-label" style="font-size: 0.84rem; display: block; margin-bottom: 6px;">Rating *</label>
                <input type="hidden" name="rating" id="reviewRatingInput" value="">
                <div id="starRatingPicker" role="radiogroup" aria-label="Rate out of 5 stars"
                     style="display: inline-flex; align-items: center; gap: 6px; padding: 6px 10px; background: #ffffff; border: 1px solid var(--border-color); border-radius: 10px;">
                    <% for (int sVal = 1; sVal <= 5; sVal++) { %>
                        <button type="button" class="star-pick-btn" data-value="<%= sVal %>"
                                aria-label="<%= sVal %> out of 5 stars"
                                style="background: none; border: none; padding: 2px 3px; font-size: 1.7rem; line-height: 1; color: #cbd5e1; cursor: pointer; transition: transform 0.12s ease, color 0.12s ease;">
                            ★
                        </button>
                    <% } %>
                </div>
                <div id="starRatingHint" style="display: none; font-size: 0.78rem; color: #dc2626; margin-top: 4px; font-weight: 600;">
                    Please tap a star rating (1 to 5).
                </div>
            </div>
            <script>
                (function () {
                    var picker = document.getElementById("starRatingPicker");
                    var input = document.getElementById("reviewRatingInput");
                    var hint = document.getElementById("starRatingHint");
                    if (!picker || !input) return;

                    var buttons = picker.querySelectorAll(".star-pick-btn");
                    var selected = 0;

                    function paint(val) {
                        buttons.forEach(function (btn) {
                            var v = parseInt(btn.getAttribute("data-value"), 10);
                            btn.style.color = v <= val ? "#f59e0b" : "#cbd5e1";
                        });
                    }

                    buttons.forEach(function (btn) {
                        var v = parseInt(btn.getAttribute("data-value"), 10);
                        btn.addEventListener("mouseenter", function () { paint(v); });
                        btn.addEventListener("mouseleave", function () { paint(selected); });
                        btn.addEventListener("click", function () {
                            selected = v;
                            input.value = String(v);
                            if (hint) hint.style.display = "none";
                            paint(selected);
                        });
                    });

                    var form = picker.closest("form");
                    if (form) {
                        form.addEventListener("submit", function (e) {
                            if (!input.value) {
                                e.preventDefault();
                                if (hint) hint.style.display = "block";
                            }
                        });
                    }
                })();
            </script>

            <div class="form-group" style="margin-bottom: 14px;">
                <label class="form-label" style="font-size: 0.84rem;">Your Review &amp; Suggestions *</label>
                <textarea name="reviewText" class="form-control" rows="3"
                          placeholder="What do you like or what should we improve on the website?" required></textarea>
            </div>

            <button type="submit" class="btn btn-primary"
                    style="width: 100%; padding: 10px 16px; font-weight: 700; border: none; border-radius: var(--radius-sm); cursor: pointer;">
                Publish Review ⭐
            </button>
        </form>

        <!-- Published Reviews List -->
        <div>
            <h3 style="font-size: 1.05rem; font-weight: 700; margin-bottom: 12px; color: var(--text-primary);">
                💬 Recent User &amp; Farmer Reviews
            </h3>

            <% if (publicReviews != null && !publicReviews.isEmpty()) { %>
                <div style="display: flex; flex-direction: column; gap: 12px; max-height: 360px; overflow-y: auto; padding-right: 4px;">
                    <% for (SiteReview rev : publicReviews) { %>
                        <div style="border: 1px solid var(--border-color); border-radius: 10px; padding: 13px 15px; background: #ffffff;">
                            <div style="display: flex; justify-content: space-between; align-items: center; gap: 10px; margin-bottom: 6px; flex-wrap: wrap;">
                                <strong style="color: var(--text-primary); font-size: 0.94rem;">
                                    👤 <%= escFeedback(rev.getReviewerName()) %>
                                </strong>
                                <span style="color: #d97706; font-weight: 700; letter-spacing: 1px; font-size: 0.95rem;">
                                    <%= renderStars(rev.getRating()) %>
                                </span>
                            </div>
                            <p style="color: var(--text-secondary); font-size: 0.9rem; margin-bottom: 6px; line-height: 1.45;">
                                <%= escFeedback(rev.getReviewText()) %>
                            </p>
                            <div style="font-size: 0.76rem; color: #94a3b8;">
                                <%= rev.getCreatedAt() %>
                            </div>
                        </div>
                    <% } %>
                </div>
            <% } else { %>
                <div style="border: 1px dashed var(--border-color); border-radius: 10px; padding: 28px; text-align: center; color: var(--text-secondary);">
                    No reviews yet. Be the first farmer or visitor to share your review!
                </div>
            <% } %>
        </div>
    </div>
</section>
