//
//  ShoppingListTests.swift
//  ShoppingListTests
//
//  Created by user271005 on 2/22/25.
//

import XCTest
@testable import Calc

class ViewControllerTests: XCTestCase {
    var viewController: ViewController!

    override func setUp() {
        super.setUp()
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        viewController = storyboard.instantiateViewController(withIdentifier: "ViewController") as? ViewController
        viewController.loadViewIfNeeded()
    }

    func testTextFieldUpdatesLabel() throws {
        let button = UIButton()
        
        // 1. Initial state
        XCTAssertEqual(viewController.calc_text.text, "")

        // 2. new digit
        viewController.oneClick(button)
        XCTAssertEqual(viewController.calc_text.text, "1")
        
        // 3. two digits
        viewController.twoClick(button)
        XCTAssertEqual(viewController.calc_text.text, "12")
        
        // 4. only one dot per number
        viewController.dotClick(button)
        viewController.threeClick(button)
        viewController.dotClick(button)
        viewController.fourClick(button)
        XCTAssertEqual(viewController.calc_text.text, "12.34")
        
        // 5. sum
        viewController.sumClick(button)
        viewController.fiveClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "17.34")
        
        // 6. sub
        viewController.subClick(button)
        viewController.sixClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "11.34")
        
        // 7. mul
        viewController.mulClick(button)
        viewController.sevenClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "79.38")
        
        // 8. div
        viewController.divClick(button)
        viewController.eightClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "9.9225")
        
        // 9. div by zero
        viewController.nineClick(button)
        viewController.divClick(button)
        viewController.zeroClicked(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "dzielenie przez 0!")
        
        // 23. error message as one char for backspace
        viewController.backspace(button)
        XCTAssertEqual(viewController.calc_text.text, "")
        
        // 10. pow
        viewController.threeClick(button)
        viewController.powClick(button)
        viewController.twoClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "9.0")
        
        // 11. clear
        viewController.clearClick(button)
        XCTAssertEqual(viewController.calc_text.text, "")
        
        // 12. pi
        viewController.piClick(button)
        XCTAssertEqual(viewController.calc_text.text, String(Double.pi))
        
        // 13. e
        viewController.clearClick(button)
        viewController.eClick(button)
        XCTAssertEqual(viewController.calc_text.text, String(exp(1.0)))
        
        // 14. procent
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.proClick(button)
        viewController.twoClick(button)
        viewController.zeroClicked(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "0.4")
        
        // 15. back
        viewController.backspace(button)
        XCTAssertEqual(viewController.calc_text.text, "0.")
        
        // 16. trailing dot
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "0.0")
        
        // 17. ln
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.logClick(button)
        XCTAssertEqual(viewController.calc_text.text, String(log(2.0)))
        
        // 18. negative
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.minClick(button)
        XCTAssertEqual(viewController.calc_text.text, "-2")
        
        // 19. revert negative
        viewController.minClick(button)
        XCTAssertEqual(viewController.calc_text.text, "2")
        
        // 20. ln of negative
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.minClick(button)
        viewController.logClick(button)
        XCTAssertEqual(viewController.calc_text.text, "ln(x) tylko dla x>0")
        
        // 21. error message as one char for backspace
        viewController.backspace(button)
        XCTAssertEqual(viewController.calc_text.text, "")
        
        // 22. ln of negative
        viewController.clearClick(button)
        viewController.twoClick(button)
        XCTAssertEqual(viewController.calc_text.text, "2")
     
        // 24. sum then sub = sub
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.sumClick(button)
        viewController.subClick(button)
        viewController.twoClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "0.0")
        
        // 25. sum then mul then sum = sum
        viewController.clearClick(button)
        viewController.twoClick(button)
        viewController.sumClick(button)
        viewController.mulClick(button)
        viewController.sumClick(button)
        viewController.threeClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "5.0")
        
        // 26. zero before dot not required
        viewController.clearClick(button)
        viewController.dotClick(button)
        viewController.twoClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "0.2")
        
        // 27. also during calculations
        viewController.clearClick(button)
        viewController.dotClick(button)
        viewController.twoClick(button)
        viewController.sumClick(button)
        viewController.twoClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "2.2")
        
        // 28. can produce inf
        viewController.clearClick(button)
        for _ in 1...20 {
            viewController.nineClick(button)
        }
        viewController.powClick(button)
        for _ in 1...20 {
            viewController.nineClick(button)
        }
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "inf")
        
        // 29. backspace treat inf as single character
        viewController.backspace(button)
        XCTAssertEqual(viewController.calc_text.text, "")
        
        // 30. inf x 2 = inf
        viewController.clearClick(button)
        for _ in 1...20 {
            viewController.nineClick(button)
        }
        viewController.powClick(button)
        for _ in 1...20 {
            viewController.nineClick(button)
        }
        viewController.calcClick(button)
        viewController.mulClick(button)
        viewController.twoClick(button)
        viewController.calcClick(button)
        XCTAssertEqual(viewController.calc_text.text, "inf")
    }
}
