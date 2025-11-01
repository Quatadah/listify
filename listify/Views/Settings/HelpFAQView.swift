//
//  HelpFAQView.swift
//  listify
//
//  Created by Quatadah Nasdami on 31/10/2025.
//

import SwiftUI

struct HelpFAQView: View {
    @State private var searchText = ""
    @State private var expandedSections: Set<UUID> = []
    
    let faqCategories = [
        FAQCategory(
            title: "Getting Started",
            questions: [
                FAQ(question: "How do I create a shopping list?", answer: "Tap the + button in the My Lists tab to create a new shopping list. Enter a name and tap Create."),
                FAQ(question: "How do I add items to a list?", answer: "Open a list and tap the + button at the bottom. Enter the item name, optionally select a category, and tap Add Item."),
                FAQ(question: "Can I organize items by category?", answer: "Yes! When adding or editing an item, you can assign it to a category. You can also manage categories in Settings.")
            ]
        ),
        FAQCategory(
            title: "Sharing & Collaboration",
            questions: [
                FAQ(question: "How do I share a list?", answer: "Open a list, tap the share button in the top right, and either show the QR code or copy the shareable link."),
                FAQ(question: "How do I join a shared list?", answer: "Go to the Shared Lists tab, tap the + button, and either scan a QR code or enter a share code."),
                FAQ(question: "Can multiple people edit a list?", answer: "Yes! Anyone with access to a shared list can add, edit, or check off items.")
            ]
        ),
        FAQCategory(
            title: "Lists Management",
            questions: [
                FAQ(question: "How do I archive a list?", answer: "Archive functionality is available in the list details. Archived lists can be found in Settings > Archived Lists."),
                FAQ(question: "Can I delete a list?", answer: "Yes, you can delete lists you created. Swipe left on a list or use the delete option in list details."),
                FAQ(question: "How do I sort items in a list?", answer: "Tap the sort button in a list's toolbar to sort by Category, Alphabetical, or Checked Status.")
            ]
        ),
        FAQCategory(
            title: "Account & Settings",
            questions: [
                FAQ(question: "How do I change my profile picture?", answer: "Go to Settings > Profile and tap on your profile picture to select a new image from your photo library."),
                FAQ(question: "Can I customize categories?", answer: "Yes! Go to Settings > Categories to add, edit, or delete custom categories."),
                FAQ(question: "How do I sign out?", answer: "Go to Settings and tap Sign Out at the bottom of the screen.")
            ]
        )
    ]
    
    var filteredCategories: [FAQCategory] {
        if searchText.isEmpty {
            return faqCategories
        }
        return faqCategories.map { category in
            FAQCategory(
                title: category.title,
                questions: category.questions.filter {
                    $0.question.localizedCaseInsensitiveContains(searchText) ||
                    $0.answer.localizedCaseInsensitiveContains(searchText)
                }
            )
        }.filter { !$0.questions.isEmpty }
    }
    
    var body: some View {
        List {
            ForEach(filteredCategories) { category in
                Section {
                    ForEach(category.questions) { faq in
                        DisclosureGroup(isExpanded: Binding(
                            get: { expandedSections.contains(faq.id) },
                            set: { isExpanded in
                                if isExpanded {
                                    expandedSections.insert(faq.id)
                                } else {
                                    expandedSections.remove(faq.id)
                                }
                            }
                        )) {
                            Text(faq.answer)
                                .font(AppTheme.subheadline)
                                .foregroundColor(AppColors.secondaryText)
                                .padding(.vertical, 8)
                        } label: {
                            Text(faq.question)
                                .font(AppTheme.body)
                                .foregroundColor(AppColors.primaryText)
                        }
                    }
                } header: {
                    Text(category.title)
                }
            }
        }
        .searchable(text: $searchText, prompt: "Search help topics")
        .navigationTitle("Help & FAQ")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FAQCategory: Identifiable {
    let id = UUID()
    let title: String
    let questions: [FAQ]
}

struct FAQ: Identifiable {
    let id = UUID()
    let question: String
    let answer: String
}

#Preview {
    NavigationStack {
        HelpFAQView()
    }
}

