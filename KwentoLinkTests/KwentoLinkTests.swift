//
//  KwentoLinkTests.swift
//  KwentoLinkTests
//
//  Created by Kevin Roy on 2025-10-17.
//

import Testing
@testable import KwentoLink

struct KwentoLinkTests {

    @Test func ilocanoIsSelectable() {
        #expect(Language.allCases.contains(.ilocano))
        #expect(Language.ilocano.displayName == "Ilocano")
    }

    @MainActor @Test func pickingTheOtherSidesLanguageSwaps() {
        let viewModel = TranslationViewModel()
        viewModel.selectTarget(.ilocano)
        #expect(viewModel.sourceLanguage == .english)
        viewModel.selectSource(.ilocano)
        #expect(viewModel.sourceLanguage == .ilocano)
        #expect(viewModel.targetLanguage == .english)
    }

}
