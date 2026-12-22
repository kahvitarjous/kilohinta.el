;;; kilohinta.el --- Compare grocery offers by price per kilo -*- lexical-binding: t; -*-

;; Author: Kahvi Tarjous <support@kahvitarjous.com>
;; Assisted-by: Muse Spark
;; Version: 1.0.0
;; Package-Requires: ((emacs "27.1"))
;; Keywords: convenience
;; URL: https://kahvitarjous.com/kahvin-kilohinta/

;; This file is licensed under the MIT license; see the LICENSE file.

;;; Commentary:

;; Compare grocery offers by price per kilo (kilohinta, EUR/kg).  Pack
;; sizes differ (450 g vs 500 g coffee bags are the classic Finnish
;; example), so the shelf price alone does not tell you which offer is
;; cheaper.
;;
;; `M-x kilohinta-calculate' prompts for a shelf price and pack weight
;; and inserts the EUR/kg at point.  `M-x kilohinta-compare-region'
;; ranks selected lines of the form "Name; price; weight" cheapest
;; EUR/kg first.
;;
;; Live calculator: https://kahvitarjous.com/kahvin-kilohinta/

;;; Code:

(defgroup kilohinta nil
  "Compare grocery offers by price per kilo."
  :group 'convenience)

(defun kilohinta-parse-price (text)
  "Parse a Finnish shelf price TEXT like \"5,49\" to euros as a float."
  (let ((value (string-to-number
                (replace-regexp-in-string
                 "[ \u20ac]" ""
                 (replace-regexp-in-string "," "." text)))))
    (when (< value 0)
      (user-error "Price must not be negative"))
    value))

(defun kilohinta-parse-weight-grams (text)
  "Parse a pack weight TEXT like \"450 g\" or \"1 kg\" to grams."
  (let* ((cleaned (replace-regexp-in-string
                   " " "" (replace-regexp-in-string "," "." (downcase text))))
         (grams (cond
                 ((string-suffix-p "kg" cleaned)
                  (* 1000.0 (string-to-number (substring cleaned 0 -2))))
                 ((string-suffix-p "g" cleaned)
                  (string-to-number (substring cleaned 0 -1)))
                 (t (string-to-number cleaned)))))
    (when (<= grams 0)
      (user-error "Weight must be positive"))
    grams))

(defun kilohinta-price-per-kilo (price grams)
  "Return EUR per kilogram for pack PRICE and weight GRAMS."
  (when (< price 0)
    (user-error "Price must not be negative"))
  (when (<= grams 0)
    (user-error "Weight must be positive"))
  (/ price (/ grams 1000.0)))

(defun kilohinta-format-eur-per-kilo (value)
  "Format VALUE Finnish style, e.g. \"12,20 EUR/kg\" with decimal comma."
  (concat (replace-regexp-in-string
           "\\." "," (format "%.2f" value))
          " \u20ac/kg"))

;;;###autoload
(defun kilohinta-calculate (price weight)
  "Insert the price per kilo for shelf PRICE and pack WEIGHT at point.
Interactively, prompt for both; Finnish decimal commas and g/kg
weights are accepted, e.g. price \"5,49\" and weight \"450 g\"."
  (interactive (list (read-string "Shelf price (EUR, e.g. 5,49): ")
                     (read-string "Pack weight (e.g. 450 g or 1 kg): ")))
  (insert (kilohinta-format-eur-per-kilo
           (kilohinta-price-per-kilo (kilohinta-parse-price price)
                                     (kilohinta-parse-weight-grams weight)))))

;;;###autoload
(defun kilohinta-compare-region (beg end)
  "Rank offer lines between BEG and END cheapest EUR/kg first.
Each line has the form \"Name; price; weight\", for example
\"Coffee B; 5,49; 450 g\".  The ranking is inserted after the region."
  (interactive "r")
  (let (offers)
    (dolist (line (split-string (buffer-substring-no-properties beg end) "\n"))
      (when (string-match-p ";" line)
        (let ((parts (mapcar #'string-trim (split-string line ";"))))
          (unless (= (length parts) 3)
            (user-error "Expected \"name; price; weight\": %s" line))
          (push (list (nth 0 parts)
                      (kilohinta-parse-price (nth 1 parts))
                      (kilohinta-parse-weight-grams (nth 2 parts)))
                offers))))
    (unless offers
      (user-error "No offer lines in region"))
    (setq offers
          (sort offers
                (lambda (a b)
                  (< (kilohinta-price-per-kilo (nth 1 a) (nth 2 a))
                     (kilohinta-price-per-kilo (nth 1 b) (nth 2 b))))))
    (goto-char end)
    (insert "\nKilohinta comparison (cheapest first):\n")
    (dolist (offer offers)
      (insert (format "- %s: %s\n" (nth 0 offer)
                      (kilohinta-format-eur-per-kilo
                       (kilohinta-price-per-kilo (nth 1 offer) (nth 2 offer))))))))

(provide 'kilohinta)
;;; kilohinta.el ends here
